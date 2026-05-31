/*-----------------------------------------------------------------------------
	Devastator
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class Devastator extends dnWeapon;

#exec OBJ LOAD FILE=..\Meshes\c_dnWeapon.dmx
#exec OBJ LOAD FILE=..\Sounds\dnsWeapn.dfx
#exec OBJ LOAD FILE=..\Textures\m_dnWeapon.dtx

var sound	DryFireSound;
var	bool 	isFired;

/*-----------------------------------------------------------------------------
	Fire Events
-----------------------------------------------------------------------------*/

function Projectile ProjectileFire( class<projectile> ProjClass, float ProjSpeed, bool bWarn, vector inFireOffset )
{
	local Vector Start, X, Y, Z, HitLocation, HitNormal;
	local float BestAim, BestDist;
	local actor BestTarget, HitActor;
	local float Dist;
	local Projectile Proj;
	
	Owner.MakeNoise( Instigator.SoundDampening );
	GetAxes( Instigator.ViewRotation, X, Y, Z );
	Start = Owner.Location + Instigator.BaseEyeHeight * vect(0,0,1) + X*10;
	AdjustedAim = Instigator.AdjustAim(ProjSpeed, Start, AimError, True, bWarn);	
	bestAim = 0.93;
	BestTarget = Pawn(Owner).PickTarget( BestAim, BestDist, vector( Pawn(Owner).Rotation ), Pawn(Owner).Location );

	if ( BestTarget != None && ( BestTarget.IsA('AlienPig') || BestTarget.IsA('Octabrain') ) )
	{
		Dist = VSize(BestTarget.Location - Location);
		Pawn(BestTarget).NotifyDodge( Start + vector( AdjustedAim ) * Dist );
	}

	if( !isFired )
	{
		Proj = Spawn( ProjClass,,, Start, AdjustedAim );
		Start.Y = Start.Y + 24;
		isFired = true;
	}
	else
	{
		Start.Y = Start.Y - 24;
		Proj = Spawn( ProjClass,,, Start, AdjustedAim );
		isFired = false;
	}

	return Proj;
}

// Plays a dry fire sound if we are out of ammo.
simulated function bool ClientFire()
{
	if ( AmmoType.OutOfAmmo() )
		PlayOwnedSound( DryFireSound );

	return Super.ClientFire();
}

function Fire()
{
	// The Cycloid Emperor fire special rockets.
	if( !Owner.IsA('PlayerPawn') )
		ProjectileClass = class'dnGame.EDFRocket';
	else
		ProjectileClass = default.ProjectileClass;

	if ( AmmoType.OutOfAmmo() )
		PlayOwnedSound( DryFireSound );

    if ( (AmmoName == None ) || ( AmmoType.UseAmmo(1) ) )
    {
		// Do firing animation & firing state.
		bAltFiring = false;
		GotoState('Firing');
		StartFiring();
		ClientFire();

		// Reduce the loaded ammo count.
		AmmoLoaded--;

		// Perform hit logic.
        if ( bInstantHit )
		{
			Owner.MakeNoise( Pawn(Owner).SoundDampening );
            if( !bOwnerFire )
				TraceFire( Owner, 0.0, 0.0, !bWeaponPenetrates );
			else
				Owner.TraceFire( Owner, 0.0, 0.0, !bWeaponPenetrates );
		}
		else
		{
			if ( ProjectileClass != None )
	            ProjectileFire( ProjectileClass, ProjectileSpeed, false, FireOffset );
		}
	}

	// Check to see if we ignited the area.
	CheckForAreaIgnition( bFireIgnites );
}

/*-----------------------------------------------------------------------------
	Reloading
-----------------------------------------------------------------------------*/

// We return false, because the RPG never reloads.  Reloading is a part of firing.
simulated function bool GottaReload()
{
	return false;
}

// Do nothing.
simulated function ClientReload()
{
}

// Do nothing here also.
function Reload()
{
}

/*-----------------------------------------------------------------------------
	States.
-----------------------------------------------------------------------------*/

state Firing
{
	simulated function FinishFire()
	{
		GotoState('Idle');
	}
}

DefaultProperties
{
    SAnimIdleSmall(0)=(AnimSeq=IdleA,AnimRate=1.000000,AnimTween=0.000000,AnimChance=0.5)
	SAnimIdleSmall(1)=(AnimSeq=IdleB,AnimRate=1.000000,AnimTween=0.000000,AnimChance=0.5)
	SAnimIdleLarge(0)=(AnimSeq=IdleC,AnimRate=1.000000,AnimTween=0.000000,AnimChance=0.8)
	
	// [JM] Playing the sounds twice is a bit of a hack, but I had to. For some reason it plays too quiet otherwise.
	//      Need input from other devs.
	SAnimFire(0)=(AnimChance=1.000000,animSeq=Fire,AnimRate=5.000000,AnimSound=Sound'dnsWeapn.RPG.RPGFire01',AnimSound2=Sound'dnsWeapn.RPG.RPGFire01')

    NotifySounds(0)=Sound'dnsWeapn.m16.M16Cock1'

    AmmoName=Class'dnGame.rocketPack'
	AmmoItemClass=class'HUDIndexItem_RPG'
    ReloadCount=0
	ReloadClipAmmo=0
    PickupAmmoCount(0)=99

    FireOffset=(X=0.0,Y=0.0,Z=0.0)

    AIRating=0.900000
    AutoSwitchPriority=8

	ItemName="Devastator"

	PlayerViewScale=0.1
    PlayerViewOffset=(X=01.55,Y=-0.3,Z=-6.85)
    PlayerViewMesh=Mesh'c_dnWeapon.rpg'
    PickupViewMesh=Mesh'c_dnWeapon.w_rpg'
    ThirdPersonMesh=Mesh'c_dnWeapon.w_rpg'

    PickupSound=Sound'a_inventory.Items.WeaponPickup'

    Icon=Texture'hud_effects.mitem_RPG'
	PickupIcon=Texture'hud_effects.am_rpg'

    AnimRate=0.750000

    Mesh=Mesh'c_dnWeapon.w_rpg'

    SoundRadius=128
    SoundVolume=255

    CollisionHeight=8.000000

	bShrunkProjectile=false
	bShrunkAltProjectile=false
	ProjectileClass=class'dnRocket'
	bMultiMode=false
	
	DryFireSound=sound'dnsWeapn.foley.DryFire01'

	dnCategoryPriority=2
	dnInventoryCategory=2

	RunAnim=(AnimSeq=A_Run_RPG,AnimChan=WAC_All,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    FireAnim=(AnimSeq=T_RPGFire,AnimChan=WAC_Top,AnimRate=10.0,AnimTween=0.1,AnimLoop=false)
    AltFireAnim=(AnimSeq=T_RPGFire,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)
    IdleAnim=(AnimSeq=T_RPGIdle,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    CrouchIdleAnim=(AnimSeq=T_CrchIdle_GenGun,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    CrouchWalkAnim=(AnimSeq=A_CrchWalk_GenGun,AnimChan=WAC_All,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    CrouchFireAnim=(AnimSeq=T_CrchFire_GenGun,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)

	MuzzleFlashOrigin=(X=0,Y=0,Z=0)
	MuzzleFlashClass=class'dnMuzzleRPG'
	MuzzleFlashSprites(0)=texture'm_dnWeapon.muzzleflash11arc'
	MuzzleFlashSprites(1)=texture'm_dnWeapon.muzzleflash11brc'
	NumFlashSprites=1
	SpriteFlashX=260.0
	SpriteFlashY=130.0
	MuzzleFlashScale=7
	UseSpriteFlash=true
	MuzzleFlashLength=0.12
	bMultiFrameFlash=true
	bMuzzleFlashRotates=false

	LodMode=LOD_Disabled

	CrosshairIndex=7

	bFireIgnites=true
}