//=============================================================================
// Freezer
// Created by: Brandon Reinhart
// Edited by: Futuretime23, Krispy, LiquidOtacon
// Edited on: 4/29/2023
//
// 	"Goodnight, sweet prince."
//
// Changelog:
//	   	10/25/2022 - Animation and sound fixes associated with reloading
//	   	2/12/2023 - Changed weapon pickup for freezer weapon
//		3/20/2023 - Added new Freezer World Model: LO
//		4/29/2023 - Added code to make it so the Freezer visably uses its ammo, Thanks Rainbow!: LO
//=============================================================================
class Freezer extends dnWeapon;

#exec OBJ LOAD FILE=..\Sounds\dnsWeapn.dfx

var SoftParticleSystem NozzleStream, DamageStream;
var bool bStreamOn;

var sound DryFireSound;
var sound FreezerStartSound, FreezerLoopSound, FreezerStopSound;

/*-----------------------------------------------------------------------------
	Object
-----------------------------------------------------------------------------*/

simulated function Destroyed()
{
	if ( NozzleStream != None )
	{
		NozzleStream.Destroy();
		NozzleStream = None;
	}
	if ( DamageStream != None )
	{
		DamageStream.Destroy();
		DamageStream = None;
	}
	// Make sure associated effects are destroyed.
	if ( Owner != None )
		Owner.StopSound( SLOT_Talk );
	
	Super.Destroyed();
}



/*-----------------------------------------------------------------------------
	Firing
-----------------------------------------------------------------------------*/

function Fire()
{
	// Do firing animation & firing state.
	bAltFiring = false;
	GotoState('Firing');
	StartFiring();
	ClientFire();
}

simulated function bool ClientAltFire()
{
	if ( AmmoType.GetModeAmmo() < 50 )
	{
		PlayOwnedSound( DryFireSound );
		return false;
	}

	return Super.ClientAltFire();
}

function AltFire()
{	
	if (PlayerPawn(Owner).bFrozen)
		return;
	
	if ( AmmoType.GetModeAmmo() < 50 )
	{
		if ( Owner.IsA('PlayerPawn') )
		PlayerPawn(Owner).bAltFire = 0;
		PlayOwnedSound( DryFireSound );
		return;
	}

	// Do firing animation & firing state.
	bAltFiring = true;
	GotoState('Firing');
	StartFiring();
	ClientAltFire();
}


/*-----------------------------------------------------------------------------
	Weapon Effects
-----------------------------------------------------------------------------*/

// Handles weapon impulse events.
simulated function WeaponStateChanges()
{
    if ( bNetOwner || Role == ROLE_Authority )
        return;

	if ( WeaponState == LastWeaponState )
		return; // Only do this stuff if the weapon state has changed.

    switch ( WeaponState )
    {
    case WS_FIRE:
        if ( WeaponFireImpulse != LastWeaponFireImpulse )  // Only do effect if the impulse has updated
        {
			ClientSideEffects();

			if ( !bStreamOn && (SpecialFireCode == 0) )
			{
				// Non controlling remote client stream on.
				SpawnNozzleStream();
				ToggleStream( NozzleStream );
			}

            LastWeaponFireImpulse = WeaponFireImpulse;
        }
        break;
	case WS_FIRE_STOP:
	case WS_IDLE_SMALL:
	case WS_IDLE_LARGE:
		if ( bStreamOn && (SpecialFireCode == 0) )
		{
			// Non controlling remote client stream off.
			ToggleStream( NozzleStream );
		}
		break;
    default:
        break;
    }

    LastWeaponState = WeaponState;
}

// The damage stream is the version of the stream system that does damage.
// It only exists on the server and is never visible.
simulated function SpawnDamageStream()
{
	local vector FreezeOffset, X, Y, Z;

	if ( DamageStream != None )
		return;

	GetAxes( Pawn(Owner).ViewRotation, X, Y, Z );
	FreezeOffset = Owner.Location + CalcDrawOffset() + FireOffset.X*X + FireOffset.Y*Y + FireOffset.Z*Z;
	DamageStream = spawn( class'dnFreezeRayFX_NozzleStream',,, FreezeOffset );
	DamageStream.CollisionInstigator = Pawn(Owner);
	DamageStream.InheritVelocityActor = Owner;
	DamageStream.SetOnlyOwnerSee( true );
}

// The nozzle stream is used for the visual side of things and may be updated like the damage stream
// or, in third person, mounted to the tip of the gun.
simulated function SpawnNozzleStream()
{
	local vector FreezeOffset, X, Y, Z;

	if ( NozzleStream != None )
		return;

	// Mount the muzzle anchor if we haven't yet.
	MountMuzzleAnchor();

	GetAxes( Pawn(Owner).ViewRotation, X, Y, Z );
	FreezeOffset = Owner.Location + CalcDrawOffset() + FireOffset.X*X + FireOffset.Y*Y + FireOffset.Z*Z;
	NozzleStream = spawn( class'dnFreezeRayFX_NozzleStream',,, FreezeOffset );
	NozzleStream.CollisionInstigator = Pawn(Owner);
	NozzleStream.InheritVelocityActor = Owner;
	NozzleStream.UseParticleCollisionActors = false;
	bStreamOn = false;

	if ( !Pawn(Owner).IsLocallyControlled() )
	{
		NozzleStream.SetPhysics( PHYS_MovingBrush );
		NozzleStream.AttachActorToParent( MuzzleAnchor, true, true );
		NozzleStream.MountOrigin.Z += 8;
	}
}

// Toggles a stream on and off.
simulated function ToggleStream( SoftParticleSystem inStream )
{
	if ( inStream != None )
	{
//		GlobalTrigger( inStream.Tag );
		inStream.Trigger( Self, None );
		if ( inStream == NozzleStream )
			bStreamOn = !bStreamOn;
	}
}

// Updates a stream's origin offset.
simulated function UpdateStream( float DeltaTime, SoftParticleSystem inStream )
{
	local vector X, Y, Z, FreezeOffset;
	local float PressureFactor;

	// Update the flame's location.
	GetAxes( Pawn(Owner).ViewRotation, X, Y, Z );
	FreezeOffset = Owner.Location + CalcDrawOffset() + FireOffset.X*X + FireOffset.Y*Y + FireOffset.Z*Z;
	inStream.SetLocation( FreezeOffset );
	inStream.SetRotation( Pawn(Owner).ViewRotation );
}

simulated function Tick( float DeltaTime )
{
	if ( Instigator != None )
	{
		if ( Role == ROLE_Authority )
		{
			if ( DamageStream != None )
				UpdateStream( DeltaTime, DamageStream );
		}
		if ( Instigator.IsLocallyControlled() )
		{
			if ( NozzleStream != None )
				UpdateStream( DeltaTime, NozzleStream );
		}
	}

	Super.Tick( DeltaTime );
}



/*-----------------------------------------------------------------------------
	States
-----------------------------------------------------------------------------*/

state Firing
{	ignores Reload, ClientReload;
	function UnFire()
	{
		if ( !bAltFiring && (FireAnimSentry != AS_Stop) )
			AnimFireStop();
	}

	simulated function AnimFireStart()
	{
		FireAnimSentry = AS_Start;
		if ( bAltFiring )
			WpnAltFireStart();
		else
		{		WpnFireStart();
		// Play start up sound.
		Owner.PlaySound( FreezerStartSound, SLOT_Talk );
		}
	}

	simulated function AnimFire()
	{
		FireAnimSentry = AS_Middle;
		if ( bAltFiring )
			WpnAltFire();
		else
			WpnFire();

		if ( !bStreamOn && !bAltFiring )
		{
			ToggleStream( DamageStream );
			ToggleStream( NozzleStream );
		}

		if ( bAltFiring )
		{
			if ( PlayerPawn( Owner ) != None && !PlayerPawn( Owner ).bInfiniteAmmo )
			{
				AmmoType.UseAmmo(50);
				AmmoLoaded = 0;
			}

			Owner.PlaySound(sound'dnsWeapn.Freezer.FRAltFire', SLOT_Talk, Pawn(Owner).SoundDampening*15);

			if ( bShrunkAltProjectile && (ThirdPersonScale < 0.5) && (ShrunkAltProjectileClass != None) )
	            ProjectileFire( ShrunkAltProjectileClass, AltProjectileSpeed, false, FireOffset );
			else if ( AltProjectileClass != None )
	            ProjectileFire( AltProjectileClass, AltProjectileSpeed, false, FireOffset );
		}
		
	}

	simulated function AnimFireStop()
	{
		FireAnimSentry = AS_Stop;
		if ( bAltFiring )
			WpnAltFireStop();
		else
			WpnFireStop();

		if ( bStreamOn && !bAltFiring )
		{
			SetTimer( 0.0, false );

			ToggleStream( DamageStream );
			ToggleStream( NozzleStream );
		}
			// Stop sounds.
			Owner.StopSound( SLOT_Talk );
			Owner.PlaySound( FreezerStopSound, SLOT_Talk );
	}

	simulated function AnimEnd()
	{
		if ( FireAnimSentry == AS_Start )
		{
			// Start the looping sound.
//			Owner.PlaySound( FreezerLoopSound, SLOT_Talk );
			AnimFire();
			if ( !bAltFiring )
			{
				Owner.PlaySound( FreezerLoopSound, SLOT_Talk );
				SetTimer( 0.07, true );
				if ( PlayerPawn( Owner ) != None && !PlayerPawn( Owner ).bInfiniteAmmo )
				{
					AmmoLoaded--;
					AmmoType.UseAmmo(1);
				}
			}
		}
		else if ( FireAnimSentry == AS_Middle )
		{
			if ( CanFire() )
			{
				if ( ButtonFire() )
				{
					AnimFire();
					return;
				}
				else if ( ButtonAltFire() )
				{
					ChooseAltFire();
					return;
				}
			}

			if ( HasFireStop() )
				AnimFireStop();
			else
				FinishFire();
		}
		else if ( FireAnimSentry == AS_Stop )
			FinishFire();
	}

	simulated function Timer( optional int TimerNum )
	{
		if ( (TimerNum == 0) && !bAltFiring )
		{
			if ( AmmoLoaded == 0 )
			{
				AnimFireStop();
			}
			else
			{
				if ( PlayerPawn( Owner ) != None && !PlayerPawn( Owner ).bInfiniteAmmo )
				{
					AmmoType.UseAmmo(1);
					AmmoLoaded--;
				}
			}
		}
		Global.Timer( TimerNum );
	}

	simulated function StartFiring()
	{
		SpawnDamageStream();
		SpawnNozzleStream();
		
		Super.StartFiring();
	}
}

	simulated function WpnIdle()
{
	// Shorter waits when compared to other weapons between large idles. This is because we in reality only have 2 idle animations.
	if ( Level.TimeSeconds > (LargeIdleTimer + (5.0+FRand()*5.0)) )
	{
		WpnIdleLarge();
		LargeIdleTimer = Level.TimeSeconds;
	}
	else
	{
		WpnIdleSmall();
	}
}

	simulated function int GetRandomWAMEntry( WAMEntry inMap[4], out WAMEntry outEntry )
{ 
                  local int i;
	local float f, chance, chanceBase;

	f = FRand();
	chanceBase = 0.0;

                 if(( AmmoLoaded <= 50 ) && ( AmmoLoaded > 37 ))
                 {
                       i = 0;
                 }
           
                 else if(( AmmoLoaded <= 37 ) && ( AmmoLoaded > 25 ))
                 {
                       i = 1;
                 }

                 else if (( AmmoLoaded <= 25 ) && ( AmmoLoaded > 12 ))
                 {
                       i = 2;
                 }

                else if (( AmmoLoaded <= 12 ))
                 {
                       i = 3;
                 }

	outEntry = inMap[i];
	return i;
}

//YOHOHO, I AM DNF 2001, MY MIXING IS TERRIBLE, YOHOHO FUCK YOU

simulated function PlayNotifySound0() { if ( (Owner == None) || (Instigator == None) ) return; Owner.PlaySound(NotifySounds[0], SLOT_None, Instigator.SoundDampening*15); }
simulated function PlayNotifySound1() { if ( (Owner == None) || (Instigator == None) ) return; Owner.PlaySound(NotifySounds[1], SLOT_None, Instigator.SoundDampening*15); }

DefaultProperties
{
	SAnimActivate(0)=(AnimChance=0.250000,animSeq=4_Activate,AnimRate=1.000000)
	SAnimActivate(1)=(AnimChance=0.250000,animSeq=3_Activate,AnimRate=1.000000)
	SAnimActivate(2)=(AnimChance=0.250000,animSeq=2_Activate,AnimRate=1.000000)
	SAnimActivate(3)=(AnimChance=0.250000,animSeq=1_Activate,AnimRate=1.000000)
	
	SAnimDeactivate(0)=(AnimChance=0.250000,animSeq=4_Deactivate,AnimRate=1.000000)
	SAnimDeactivate(1)=(AnimChance=0.250000,animSeq=3_Deactivate,AnimRate=1.000000)
	SAnimDeactivate(2)=(AnimChance=0.250000,animSeq=2_Deactivate,AnimRate=1.000000)
	SAnimDeactivate(3)=(AnimChance=0.250000,animSeq=1_Deactivate,AnimRate=1.000000)
	
	SAnimFire(0)=(AnimChance=0.250000,animSeq=4_Fire,AnimRate=1.000000)
	SAnimFire(1)=(AnimChance=0.250000,animSeq=3_Fire,AnimRate=1.000000)
	SAnimFire(2)=(AnimChance=0.250000,animSeq=2_Fire,AnimRate=1.000000)
	SAnimFire(3)=(AnimChance=0.250000,animSeq=1_Fire,AnimRate=1.000000)
	
	SAnimFireStart(0)=(AnimChance=0.250000,animSeq=4_FireStart,AnimRate=1.000000)
	SAnimFireStart(1)=(AnimChance=0.250000,animSeq=3_FireStart,AnimRate=1.000000)
	SAnimFireStart(2)=(AnimChance=0.250000,animSeq=2_FireStart,AnimRate=1.000000)
	SAnimFireStart(3)=(AnimChance=0.250000,animSeq=1_FireStart,AnimRate=1.000000)
	
	SAnimFireStop(0)=(AnimChance=0.250000,animSeq=4_FireStop,AnimRate=1.000000)
	SAnimFireStop(1)=(AnimChance=0.250000,animSeq=3_FireStop,AnimRate=1.000000)
	SAnimFireStop(2)=(AnimChance=0.250000,animSeq=2_FireStop,AnimRate=1.000000)
	SAnimFireStop(3)=(AnimChance=0.250000,animSeq=1_FireStop,AnimRate=1.000000)
	
	SAnimAltFire(0)=(AnimChance=1.000000,animSeq=ALL_AltFire,AnimRate=1.000000)
	SAnimAltFire(1)=(AnimChance=1.000000,animSeq=ALL_AltFire,AnimRate=1.000000)
	SAnimAltFire(2)=(AnimChance=1.000000,animSeq=ALL_AltFire,AnimRate=1.000000)
	SAnimAltFire(3)=(AnimChance=1.000000,animSeq=ALL_AltFire,AnimRate=1.000000)
	
	SAnimAltFireStart(0)=(AnimChance=0.250000,animSeq=4_AltFireStart,AnimRate=1.000000)
	SAnimAltFireStart(1)=(AnimChance=0.250000,animSeq=3_AltFireStart,AnimRate=1.000000)
	SAnimAltFireStart(2)=(AnimChance=0.250000,animSeq=2_AltFireStart,AnimRate=1.000000)
	SAnimAltFireStart(3)=(AnimChance=0.250000,animSeq=1_AltFireStart,AnimRate=1.000000)
	
	SAnimIdleSmall(0)=(AnimChance=0.250000,animSeq=4_IdleA,AnimRate=1.0,AnimTween=0.1)
	SAnimIdleSmall(1)=(AnimChance=0.250000,animSeq=3_IdleA,AnimRate=1.0,AnimTween=0.1)
	SAnimIdleSmall(2)=(AnimChance=0.250000,animSeq=2_IdleA,AnimRate=1.0,AnimTween=0.1)
	SAnimIdleSmall(3)=(AnimChance=0.250000,animSeq=1_IdleA,AnimRate=1.0,AnimTween=0.1)
	
	SAnimIdleLarge(0)=(AnimChance=0.250000,animSeq=4_IdleB,AnimRate=1.0,AnimTween=0.1)
	SAnimIdleLarge(1)=(AnimChance=0.250000,animSeq=3_IdleB,AnimRate=1.0,AnimTween=0.1)
	SAnimIdleLarge(2)=(AnimChance=0.250000,animSeq=2_IdleB,AnimRate=1.0,AnimTween=0.1)
	SAnimIdleLarge(3)=(AnimChance=0.250000,animSeq=1_IdleB,AnimRate=1.0,AnimTween=0.1)
	
	SAnimReload(0)=(AnimChance=0.250000,animSeq=4_Pump,AnimRate=1.000000,AnimSound=Sound'dnGame.Freezer.FRReload')
	SAnimReload(1)=(AnimChance=0.250000,animSeq=3_Pump,AnimRate=1.000000,AnimSound=Sound'dnGame.Freezer.FRReload')
	SAnimReload(2)=(AnimChance=0.250000,animSeq=2_Pump,AnimRate=1.000000,AnimSound=Sound'dnGame.Freezer.FRReload')
	SAnimReload(3)=(AnimChance=0.250000,animSeq=1_Pump,AnimRate=1.000000,AnimSound=Sound'dnGame.Freezer.FRReload')
	
	SAnimReloadStart(0)=(AnimChance=1.000000,animSeq=4_PumpStart,AnimRate=1.000000)
	SAnimReloadStart(1)=(AnimChance=1.000000,animSeq=3_PumpStart,AnimRate=1.000000)
	SAnimReloadStart(2)=(AnimChance=1.000000,animSeq=2_PumpStart,AnimRate=1.000000)
	SAnimReloadStart(3)=(AnimChance=1.000000,animSeq=1_PumpStart,AnimRate=1.000000)
	
	SAnimReloadStop(0)=(AnimChance=0.250000,animSeq=4_PumpStop,AnimRate=1.000000)
	SAnimReloadStop(1)=(AnimChance=0.250000,animSeq=3_PumpStop,AnimRate=1.000000)
	SAnimReloadStop(2)=(AnimChance=0.250000,animSeq=2_PumpStop,AnimRate=1.000000)
	SAnimReloadStop(3)=(AnimChance=0.250000,animSeq=1_PumpStop,AnimRate=1.000000)

	AmmoName=class'dnGame.FreezerAmmo'
	ReloadClipAmmo=10
	ReloadCount=50
	PickupAmmoCount(0)=50
	AmmoItemClass=class'HUDIndexItem_Freezer'
	AltAmmoItemClass=class'HUDIndexItem_FreezerAlt'
	bNoShake=True

	ItemName="Freeze Cannon"
	PlayerViewMesh=Mesh'c_dnWeapon.icecannon'
	PickupSound=Sound'a_inventory.Items.WeaponPickup'
	PickupViewMesh=DukeMesh'c_dnWeapon.w_icecannon'
	ThirdPersonMesh=DukeMesh'c_dnWeapon.w_icecannon'
    Mesh=DukeMesh'c_dnWeapon.w_icecannon'
	Icon=Texture'hud_effects.mitem_freezecannon'
    PickupIcon=texture'hud_effects.am_freezer'

	bAltFireStart=true
	bFireStart=true
	bFireStop=true

    CollisionHeight=8.0
    dnInventoryCategory=3
    dnCategoryPriority=2
    LodMode=LOD_Disabled
    PlayerViewScale=0.1
    PlayerViewOffset=(X=1.6,Y=-0.7,Z=-7.0)

	bReloadStart=true
	bReloadStop=true
	bInterruptableReload=true
	bShrunkAltProjectile=true
	FireOffset=(X=30.0,Y=-10.0,Z=-20.0)
	AltProjectileClass=class'IceNuke'
	ShrunkAltProjectileClass=class'IceNukeShrunk'
	AutoSwitchPriority=12

	RunAnim=(AnimSeq=A_Run_2HandGun,AnimChan=WAC_All,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    FireAnim=(AnimSeq=T_M16Fire,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)
    AltFireAnim=(AnimSeq=T_M16AltFire,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)
    IdleAnim=(AnimSeq=T_M16Idle,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    ReloadStartAnim=(AnimSeq=T_M16Reload,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)
    CrouchIdleAnim=(AnimSeq=T_CrchIdle_GenGun,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    CrouchWalkAnim=(AnimSeq=A_CrchWalk_GenGun,AnimChan=WAC_All,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    CrouchFireAnim=(AnimSeq=T_CrchFire_GenGun,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)
	
	
	DryFireSound=sound'dnsWeapn.foley.DryFire01'
	FreezerStartSound=Sound'dnsWeapn.Freezer.FRFireStart'
	FreezerLoopSound=Sound'dnsWeapn.Freezer.FRFireLP'
	FreezerStopSound=Sound'dnsWeapn.Freezer.FRStop'
	
	NotifySounds(0)=Sound'dnsWeapn.Freezer.FRCannisterLift'
	NotifySounds(1)=Sound'dnsWeapn.Freezer.FRCannisterSlideIn'
}
