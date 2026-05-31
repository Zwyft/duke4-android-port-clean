//=============================================================================
// Grunt
// Created by: 
// Edited by: Futuretime23 && LiquidOtacon && Krispy
// Edited on: 2/20/2023
//
// Changelog:
//	   10/25/2022 - Added attack states for using the RPG, Freezer, and Flamethrower
//	   2/18/2023  - Set bNoCollisionFail to True
//	   2/20/2023  - Refactore Grunt code
//	   3/12/2023  - Added Flashlight system from NPC.uc
//	   4/25/2023  - Re-enabled damage states - LO
//=============================================================================
class Grunt extends HumanNPC
	native;

#exec OBJ LOAD FILE=..\sounds\dnsweapn.dfx

/*-----------------------------------------------------------------------------
	Grunt Constant Vars
-----------------------------------------------------------------------------*/

const TIMER_Crouch	= 1;
const MaxCarriedWeapons = 8;

/*-----------------------------------------------------------------------------
	Grunt Laser Sight Support
-----------------------------------------------------------------------------*/

var SniperPoint TestDot;
var BeamSystem 	LaserBeam;
var bool 		bLaserBeamActive;
var actor 		DestinationActor;
var vector 		DestinationActorPos;

/*-----------------------------------------------------------------------------
	Grunt Retreat Vars
-----------------------------------------------------------------------------*/

var Actor RetreatDestination;
var vector RetreatLocation;
var name RetreatTag;

/*-----------------------------------------------------------------------------
	Grunt Startup Vars
-----------------------------------------------------------------------------*/

var( AI ) 		 bool 			bCanAltFire				?( "I will use my gun's alt-fire when attacking." );
var( AIStartup ) name			InitialCoverTag			?( "The tag to use when this pawn gets created." );
var( AIStartup ) bool			bUseInitialCoverTag		?( "Should the pawn use the InitialCoverTag tag?" );
var( AIStartup ) bool			bCoverOnAcquisition		?( "I will take cover immediately when enemy first acquired." );
var() name InactiveStance, 		ActiveStance;

var bool bKneelAtStartup;
var bool bRetreatAtStartup;
var bool bRollLeftOnSpawn;
var bool bRollRightOnSpawn;
var bool bStrafeLeftOnSpawn;
var bool bStrafeRightOnSpawn;

/*-----------------------------------------------------------------------------
	Grunt AI Movement / Rotation 
-----------------------------------------------------------------------------*/

var rotator 	AYaw1, AYaw2;
var vector 		LastSeenLocation;
var vector 		TurnDestination;

var bool 	bIsTurning;
var bool 	bAnimatePain;
var() float MaxCoverDistance			?( "Maximum distance a selectable cover point can be (in units) away from me." );

/*-----------------------------------------------------------------------------
	Grunt Combat Vars
-----------------------------------------------------------------------------*/

var Actor 				TempEnemy;
var AIFireController	FireController;
var AICoverController	CoverController;
var	CoverSpot			CurrentCoverSpot;
var dnTossedGrenade 	MyBomb;
var NavigationPoint 	CurrentCrouchNode;
var pawn 				OrderTarget;

var bool bGottaReload;
var bool bContinueFireDisabled;
var bool bDodgeSidestepDisabled;
var bool bCanSayAttackPhrase;
var bool bWaitForOrder;
var bool bOneHandedPistol;
var bool bRolling, bIntoCrouch;
var bool bWaitingForOrder;
var byte DodgeLeft, DodgeRight;

/*-----------------------------------------------------------------------------
	Grunt Misc Vars
-----------------------------------------------------------------------------*/

var FocusPoint 			TestFocus;
var( AI ) name 			SpecialCoverTag		?( "The special cover tag that this pawn would use." );
var name 				NextStateHandle;
var( AISquad ) bool 	bCompanion			?( "I'm part of a squad?" );

// SetcallBackTimer( time, true/false, function name )
// EndCallBackTimer()

cpptext
{
	virtual void EstablishCoverN(void);
}

native function EstablishCoverN();

function EnablePainAnims()
{
	bAnimatePain = true;
}

function SetAutoFireOn()
{
	local float i;

	if( Weapon.IsA( 'Pistol' ) )
		i = 0.5;
	else if( Weapon.IsA( 'Shotgun' ) )
		i = 0.15;
	else if( Weapon.IsA( 'M16' ) )
		i = 0.35;
	else if( Weapon.IsA( 'RPG' ) )
		i = 0.15;
	else if( Weapon.IsA( 'Freezer' ) )
		i = 0.15;
	else if( Weapon.IsA( 'Flamethrower' ) )
		i = 0.15;
	
	SetCallBackTimer( i, true, 'AutoFireWeapon' );
}

function SetAutoFireOff()
{
	EndCallBackTimer( 'AutoFireWeapon' );
}

function AutoFireWeapon()
{
	// FIXME: Auto reload weapon (temporary).
	if( Weapon.GottaReload() )
	{
		dnWeapon( Weapon ).AmmoType.AddAmmo( 9999, 0 );

		if( Weapon.IsA( 'Pistol' ) )
			Weapon.AmmoLoaded = 8;
		else
			Weapon.AmmoLoaded = 50;
	}

	bFire = 1;

	dnWeapon( Weapon ).FireAnim.AnimTween = 0.1;
	PlayWeaponFire();

	Weapon.Fire();
}

simulated function PostBeginPlay()
{
	local int i;
	local bool bMounted;
	local class<Weapon> WeapClass;

	bCanSayAttackPhrase = true;
	bAnimatePain = true;
	bWeaponNoAnimSound = true;
	bMuffledHearing = true;

	Super.PostBeginPlay();

	if( bUseFlashlight )
	{
		SetFlashlightUserRotation( true );

		MyHeldItem = spawn( class'G_Flashlight', self );
		if ( MyHeldItem != None )
		{
			MyHeldItem.bNotTargetable 		= true;
			MyHeldItem.bCollideWorld 		= false;
			MyHeldItem.DrawScale			= 0.5;
			MyHeldItem.SetCollision( false, false, false );
			MyHeldItem.MountMeshItem		= 'Brow';
			MyHeldItem.MountAngles.Pitch	= -14000;
			MyHeldItem.MountAngles.Yaw		= 15000;
			MyHeldItem.MountAngles.Roll		= 100;
			MyHeldItem.MountOrigin.X		= 0;
			MyHeldItem.MountOrigin.Y		= -6.5;
			MyHeldItem.MountOrigin.Z		= 0;
			MyHeldItem.MountType			= MOUNT_MeshBone;
			MyHeldItem.SetPhysics( PHYS_MovingBrush );
		}

		bMounted = AddMountable( MyHeldItem, false, false );
	}

	if( bShieldUser )
		CreatureGiveWeapon( class'Pistol', 300, 300 );
	else if( bSniper )
		CreatureGiveWeapon( class<Weapon>( DynamicLoadObject( "dnGame.SniperRifle", class'Class' ) ), 500, 500 );
	else if( !bSteelSkin )
	{
		for( i = MaxCarriedWeapons; i >= 0; i-- )
		{
			if( WeaponInfo[ i ].WeaponClass != "" )
			{
				if( Owner != None && Owner.IsA( 'CreatureFactory' ) )
				{
					if( !CreatureFactory( Owner ).bUseMyWeapons )
					{
						WeapClass = class<Weapon>( DynamicLoadObject( WeaponInfo[ i ].WeaponClass, class'Class' ) );
						CreatureGiveWeapon( WeapClass, WeaponInfo[ i ].PrimaryAmmoCount, WeaponInfo[ i ].AltAmmoCount );
					}
				}
				else if( !Owner.IsA( 'AIClimbControl' ) || !AIClimbControl( Owner ).bUseWeaponOverride )
				{
					WeapClass = class<Weapon>( DynamicLoadObject( WeaponInfo[ i ].WeaponClass, class'Class' ) );
					CreatureGiveWeapon( WeapClass, WeaponInfo[ i ].PrimaryAmmoCount, WeaponInfo[ i ].AltAmmoCount );
				}
			}
		}	
	}

	if( bShieldUser )
	{
		MyShield = spawn( class'EDFShield', self );
		bMounted = AddMountable( MyShield, false, false );
	}

	EstablishCoverN();
	MakeLaserBeam();
}

function EstablishCover()
{
	local CoverSpot C;

	foreach radiusactors( class'CoverSpot', C, 64 )
	{
		CurrentCoverSpot = C;
		CurrentCoverSpot.bOccupied = true;
		break;
	}
}

function AddWeaponFromFactory( class<weapon> NewWeapon, int PrimaryAmmoCount, int AlternateAmmoCount )
{
	if( !bSteelSkin )
		CreatureGiveWeapon( NewWeapon, PrimaryAmmoCount, AlternateAmmoCount );
}

function NotifyFriends()
{
	local Grunt P;
	local actor HitActor;
	local vector HitNormal, HitLocation;
	
	return;

	if( bFixedEnemy )
		return;

	bNotifiedByFriends = true;

	foreach allactors( class'Grunt', P )
	{
		if( P.bAggressiveToPlayer && P != Self && !P.IsInState( 'Sleeping' ) && !P.IsInState( 'SnatchedEffects' ) )
		{
			if( VSize( P.Location - Location ) < 1024 )
			{	
				if( LineOfSightTo( P ) || P.Tag == Tag )
				{
					P.Enemy = Enemy;
					P.bNotifiedByFriends = true;

					if( P.InitialCoverTag != '' && P.bUseInitialCoverTag )
						P.GotoState( 'NewCover' );
					else
						P.GotoState( 'Attacking' );
				}
			}
		}
	}
}

function bool CanAltFire()
{
	local float Distance, Rating;
	
	if( m16( Weapon ) != None )
	{
		Distance = VSize( Location - Enemy.Location );

		if( Distance > 750 )
			return true;
	}

	return false;

}

function bool ShouldAltFireWeapon()
{
	local Weapon w;
	local float dist;
	
	return false;

	if( Target == None )
		return( false );

	dist = VSize( Location - Target.Location );

	if( Weapon == None || !ShouldFireWeapon() )
		return( false );

	if( Weapon.IsA( 'm16' ) )
	{
		if( FriendsNearEnemy( 256 ) )
			return( false );
	}

	return(false);
}

function bool SwitchToWeapon( Weapon w )
{
	if( !bReloading )
	{
		bReloading = false;

		if( W != None )
		{
			PendingWeapon = w;

			if ( PendingWeapon == Weapon )
				PendingWeapon = None;

			if( !Weapon.IsA( 'Pistol' ) && bArmless )
			{
				PendingWeapon = None;
				return false;
			}

			if ( PendingWeapon == None )
				return(false);

			if ( Weapon == None )
				ChangedWeapon();

			if ( Weapon != PendingWeapon )
			{
				Weapon.PutDown();
				ChangedWeapon( false );
			}

			LastWeaponSwitchTime = 0;

			return(true);
		}
	}
	return false;
}

function bool CanUseWeapon( Weapon w )
{
	local bool bNoAmmo, bNoAltAmmo;

	if ( w==None )
		return( false );

	if( bArmless && !Weapon.IsA( 'Pistol' ) )
		return false;
	
	bNoAmmo = ( w.AmmoName != None );

	if( bNoAmmo && ( w.AmmoType.GetModeAmmo() > 0 ) )
		bNoAmmo = false;

	if( bNoAmmo )// && bNoAltAmmo)
		return( false );

	return( true );
}

function Weapon ChooseBestWeapon()
{
	local Weapon w;
	local float dist;

	if( Enemy == None )
		return( None );

	dist = VSize( Location - Enemy.Location );

	if( bArmless || bShieldUser )
	{
		w = Weapon( FindInventoryType( class'Pistol' ) );

		if( CanUseWeapon( W ) )
			return( W );

		Weapon.PutDown();
		Weapon = None;
		return None;
	}
	else
	{
		if( dist < 200.0 )
		{
			w = Weapon( FindInventoryType( class'Shotgun' ) );

			if( CanUseWeapon( w ) )
				return( w );
		}

		w = Weapon( FindInventoryType( class'M16' ) );

		if( CanUseWeapon( w ) )
			return( w );

		w = Weapon( FindInventoryType( class'Pistol' ) );

		if( CanUseWeapon( w ) )
			return( w );
	
		w = Weapon( FindInventoryType( class'Shotgun' ) );

		if( CanUseWeapon( w ) )
			return( w );
	}
	return( None );
}

function CreatureGiveWeapon( class<Weapon> wpnClass, int ammoCount, int altAmmoCount )
{
	if ( FindInventoryType( wpnClass ) == None )
		Level.Game.GiveWeaponTo( self, wpnClass, true );

	Weapon.bNoAnimSound = true;

	SetCallBackTimer( 0.5, false, 'WeaponSoundOn' );

	if( dnWeapon( Weapon ).IsA( 'Pistol' ) )
	{
		Weapon.AmmoLoaded = 8;
		Weapon.ReloadCount = 8;
	}

	dnWeapon( Weapon ).AmmoType.AddAmmo( 9999, 0 );
}

// This won't work for all of the weapons, fix me.
function WeaponSoundOn()
{
	Weapon.bNoAnimSound = false;
	EndCallBackTimer( 'WeaponSoundOn' );
}

function bool CanFireAtEnemy()
{
	local vector HitLocation, HitNormal,X,Y,Z, projStart;
	local actor HitActor;
	
	if( Weapon == None )
		return false;

	GetAxes( Rotation, X, Y, Z );

	projStart = Location + Weapon.CalcDrawOffset() + Weapon.FireOffset.X * X + 1.2 * Weapon.FireOffset.Y * Y + Weapon.FireOffset.Z * Z;

	if( Weapon.bInstantHit )
		HitActor = Trace( HitLocation, HitNormal, Enemy.Location + Enemy.CollisionHeight * vect( 0, 0, 0.7), projStart, true );
	else
		HitActor = Trace( HitLocation, HitNormal, projStart + FMin( 280, VSize( Enemy.Location - Location ) ) * Normal( Enemy.Location + Enemy.CollisionHeight * vect( 0, 0, 0.7 ) - Location ),  projStart, true );

	if( HitActor == Enemy || ( HitActor != None && HitActor.IsA( 'EDFShield' ) ) || ( HitActor != None && HitActor.IsA( 'dnDecoration' ) && dnDecoration( HitActor ).HealthPrefab != HEALTH_NeverBreak ) )
		return true;

	if( ( Pawn( HitActor ) != None ) && ( AttitudeTo( HitActor ) < ATTITUDE_Ignore ) )
		return false;

	if( HitActor != None && HitActor.bBlockActors )
		return false;

	return true;
}

function bool ShouldFireWeapon()
{
	local actor HitActor;
	local vector HitLocation, HitNormal;

	if( bFixedEnemy )
		return true;

	HitActor = trace( HitLocation, HitNormal, Enemy.Location, Location + ( EyeHeight * vect( 0, 0, 1 ) ), true );

	if( HitActor != None && HitActor.IsA( 'HumanNPC' ) && HitActor.Tag != HateTag )
	{
		if( bAtDuckPoint || bAtCoverPoint )
		{
			bAtDuckPoint = false;
			bAtCoverPoint = false;
		}

		bEmergencyDeparture = true;
		return false;
	}

	if( Weapon.IsA( 'RPG' ) && VSize( Location - Enemy.Location ) < 232 )
		return false;

	if( Weapon.IsA( 'RPG' ) && !CanFireAtEnemy() )
		return false;

	if( bShieldUser )
	{
		if( IsShieldBlocking() )
			return false;
	}

	if( bCanFire && bReadyToAttack )
		return true;
}

function FirePipebomb( optional actor DestActor )
{
	local vector X,Y,Z;
	local PipeBomb P;
	local vector Start;
	local rotator AdjustedAim;

	GetAxes( ViewRotation, X, Y, Z );
	Start = Location;// + Weapon.CalcDrawOffset();
	AdjustedAim = AdjustToss( 550, Start, 0.0, false, false );

	MyBomb = Spawn( class'dnTossedGrenade', self,, Start + vector( Rotation ) * 32, AdjustedAim );
	if ( MyBomb != None )
	{
		MyBomb.Velocity = Vector( MyBomb.Rotation ) * 550;     
		MyBomb.Velocity.z += 150;
	}
}

function FireWeapon()
{
	local bool bUseAltMode;

	if( Weapon!=None )
	{
		if( Enemy != None && LineOfSightTo( Enemy ) )
		{
			// bUseAltMode = ShouldAltFireWeapon();
			if( bUseAltMode )
			{
				bFire = 0;
				bAltFire = 1;
				Weapon.AltFire();
			}
			else
			{
				bFire = 1;
				bAltFire = 0;
				if( bShieldUser )
					ShieldShotCount++;
				MakeNoise( 1.0 );
				Weapon.Fire();
			}
		}
	}
}

function PlayFiring()
{
}

function ChangedWeapon( optional bool bNoSound )
{
	local int usealt;
	
	if ( Weapon == PendingWeapon )
	{
		if ( Weapon == None && !bArmless )
			SwitchToBestWeapon();
		else if ( Weapon.GetStateName() == 'DownWeapon' ) 
			Weapon.GotoState( 'Idle' );

		PendingWeapon = None;
	}
}

function bool SwitchToBestWeapon()
{
	local float rating;
	local int usealt, favalt;
	local inventory MyFav;

	if( Inventory == None || bMeleeMode )
		return false;

	if( LastWeaponSwitchTime < 5 && !Weapon.IsA( 'Shotgun' ) )
		return false;

	PendingWeapon = Inventory.RecommendWeapon( rating, usealt );

	if( PendingWeapon == None )
		return false;

	if( ( FavoriteWeapon != None ) && ( PendingWeapon.class != FavoriteWeapon ) )
	{
		MyFav = FindInventoryType( FavoriteWeapon );
		if( ( MyFav != None ) && ( Weapon( MyFav ).RateSelf( favalt ) + 0.22 > PendingWeapon.RateSelf( usealt ) ) )
		{
			usealt = favalt;
			PendingWeapon = Weapon( MyFav );
		}
	}

	if( Weapon == None )
		ChangedWeapon();
	else if( Weapon != PendingWeapon )
	{
		LastWeaponSwitchTime = 0;
		Weapon.PutDown();
	}

	if( !PendingWeapon.IsA( 'Pistol' ) && bArmless )
	{
		PendingWeapon = None;
		Weapon.PutDown();
	}
	
	if( Weapon == PendingWeapon && dnWeapon( Weapon ).AmmoType.GetModeAmmo() <= 0 )
	{
		bMeleeMode = true;
		PendingWeapon = None;
		Weapon.PutDown();
		Weapon = None;
	}

	return( usealt > 0 );
}

function ThrowWeapon()
{
	if( Level.NetMode == NM_Client )
		return;

	if( Weapon==None || !Weapon.bCanThrow )
		return;

	Weapon.Velocity = Vector( ViewRotation ) * 500 + vect( 0, 0, 220 );
	Weapon.bTossedOut = true;

	TossWeapon();

	if ( Weapon == None )
		SwitchToBestWeapon();
}

// Difference between StopFiring() and HaltFiring()? Not sure if either is necessary.
function StopFiring()
{
	bFire = 0;
	bAltFire = 0;
}

function ShootTarget(Actor NewTarget);

function WpnPlayReloadStart();

function WpnPlayReload();

function WpnPlayReloadStop();

function WpnPlayActivate()
{
	// Handle special cases.
	if( Weapon.IsA( 'MightyFoot' ) )
	{
		PlayTopAnim( 'None' );
		return;
	}

	SetUpperBodyState( UB_WeaponUp );
}

function WpnPlayDeactivated()
{
	SetUpperBodyState(UB_WeaponDown);
}

function WpnPlayFireStop()
{
}

function bool EvaluateCoverPoint( NavigationPoint NP )
{
	local float CosAngle, MinCosAngle;
	local vector VectorFromNPCToNP, VectorFromNPCToEnemy;

	if( NP == None || Enemy == None )
		return false;
	VectorFromNPCToNP = NP.Location - Location;
	VectorFromNPCToEnemy = Enemy.Location - Location;

	CosAngle = Normal( Location ) dot Normal( VectorFromNPCToEnemy );

	if( CosAngle < MinCosAngle )
		return true;

	return false;
}

function bool EvaluateCoverSpot( CoverSpot NP )
{
	local float CosAngle, MinCosAngle;
	local vector VectorFromNPCToNP, VectorFromNPCToEnemy;
	local float TempDist;

	MinCosAngle = 0.1;

	if( NP == None || Enemy == None )
		return false;
	VectorFromNPCToNP = NP.Location - Location;

	if( VSize( VectorFromNPCToNP ) > MaxCoverDistance )
		return false;

	VectorFromNPCToEnemy = Enemy.Location - Location;

	CosAngle = Normal( VectorFromNPCToNP ) dot Normal( VectorFromNPCToEnemy );

	if( CosAngle > 0.39 )
		return false;

	if( LineOfSightTo( NP ) && ActorReachable( NP ) && VSize( Location - NP.Location ) <= MaxCoverDistance )
		return true;
	
	else if( FindBestPathToward( NP, true ) )
	{
		TempDist = GetRouteLength();

		if( TempDist <= MaxCoverDistance )
			return true;
		else 
			return false;

	}
	else
		return false;
}

function bool EvaluateDuckPoint( vector FromLocation )
{
	local actor HitActor;
	local vector HitLocation, HitNormal;

	HitActor = Trace( HitLocation, HitNormal, Enemy.Location, FromLocation, true );
	if( HitActor == Enemy )
		return false;
	else
		return true;
}

function bool IsShieldBlocking()
{
	local name TopSeq;

	TopSeq = GetSequence( 1 );

	if( ( TopSeq != 'T_ShieldHitR' && TopSeq != 'T_ShieldHitL' && TopSeq != 'T_ShieldHitT' && TopSeq != 'T_ShieldHitB' && TopSeq != 'T_ShieldHitM' ) || !MyShield.bCanPlayDamage )
		return false;
	
	if( TopSeq == 'T_ShieldIdle' && MyShield.DamageTimer > 0 )
		return false;

	return true;
}

function WpnPlayAltFire()
{
	SetUpperBodyState( UB_Firing );

	if( ( dnWeapon( Weapon ) != None ) && ( dnWeapon( Weapon ).AltFireAnim.AnimSeq != '' ) )
		PlayTopAnim( dnWeapon( Weapon ).AltFireAnim.AnimSeq,,0.5 );
}

// Weapon animation handling:
function WpnPlayFire()
{
	SetUpperBodyState( UB_Firing );

	if( ShouldFireWeapon() )
	{
		if( ( dnWeapon( Weapon ) != None ) && ( dnWeapon( Weapon ).FireAnim.AnimSeq != '' ) )
		{
			if( bShieldUser )
			{
				if( GetSequence( 1 ) == 'T_ShieldFire' || GetSequence( 1 ) == 'T_ShieldOutIdle' )
					PlayTopAnim( 'T_ShieldFire',, 0.1, false );
				else
					PlayTopAnim( 'T_ShieldFire',, 0.18, false );
			}
			else
				PlayTopAnim( dnWeapon( Weapon ).GetFireAnim().AnimSeq, dnWeapon( Weapon ).GetFireAnim().AnimRate, 0.1 );
		}
	}
}

function bool DebugModeOn()
{
//	if( Level.Game.IsA( 'dnSinglePlayer' ) && dnSinglePlayer( Level.Game ).bAIDebugMode )
//		return true;

	return false;
}

function PlayRangedAttack()
{
	if( VSize( Enemy.Location - Location ) < 96 )
	{
		if( !bCompanion )
			ChooseMeleeAttackState();
		else
			GotoState('NewCover');

		return;
	}

	if( ( Enemy == None || Enemy.bDeleteMe ) || ( Enemy.IsA( 'Pawn' ) && Pawn( Enemy ).Health <= 0 ) )
	{
		if( !bSteelSkin )
			SpeechCoordinator.RequestSound( self, 'KilledDuke' );

		Enemy = None;
		bForcedAttack = false;
		HeadTrackingActor = None;

		PlayToWaiting( 0.12 );
		GotoState( 'Idling', 'EnemyDead' );

		return;
	}
	else if( CanFireAtEnemy() )
		FireWeapon();
}

//Helper Function for some leftover GotoState AttackM16s
function DetermineWeaponAttack()
{
	if( Weapon.IsA( 'M16' ) )
		GotoState( 'AttackM16' );
	else if( Weapon.IsA( 'Pistol') )
		GotoState( 'AttackPistol' );
	else if( Weapon.IsA( 'Shotgun' ) )
		GotoState( 'AttackShotgun' );
}

function ChooseAttackState( optional name NextLabel, optional bool bWounded )
{
	local float DistanceFromEnemy;
	local bool bDebugMode;
	
	HiddenReload(); //Helps stop AI shutdowns
	
	if( Enemy == None )
	{
		Enable('SeePlayer');
		GotoState( 'Idling' );
		return;
	}

	if( bWounded && MyCombatController != None )
	{
		bWounded = false;
		MyCombatController.EncroachedGrunt( CurrentCoverSpot, self, true );
		return;
	}
	
	if( NextLabel == '' )
		NextLabel = 'Begin';

	if( bRetreatAtStartup )
	{
		GotoState( 'Retreat' );
		return;
	}

	if( MyCombatController != None && !bKneelAtStartup && !bForcedAttack )
	{
		if( bCamping && !CanSee( Enemy ) )
		{
			GotoState( 'WaitingForEnemy' );
			return;
		}

		if( !bCoverOnAcquisition )
		{
			if( !MyCombatController.CheckLastOrderTime( self ) )
				DetermineWeaponAttack();
		}

		if( MyCombatController.CheckLastOrderTime( self ) )
		{
			GotoState( 'ControlledCombat' );
			return;
		}
	}

	DistanceFromEnemy = VSize( Location - Enemy.Location );
	
	if( bCoverOnAcquisition && !bKneelAtStartup )
	{
		//	bCoverOnAcquisition = false;

		if( MyCombatController != None )
		{
			GotoState( 'ControlledCombat' );
			return;
		}
		else
		{
			GotoState( 'NewCover' );
			return;
		}
	}

	// FIXME 
	if( DistanceFromEnemy <= 64 && !Weapon.IsA( 'Pistol' ) )
		ChooseMeleeAttackState();
	else if( Weapon.IsA( 'M16' ) )
	{
		if( GetPostureState() == PS_Crouching )
			NextLabel = 'AfterFire';

		GotoState( 'AttackM16', NextLabel );
	}
	else if( Weapon.IsA( 'Pistol' ) )
	{
		if( GetPostureState() == PS_Crouching )
			NextLabel = 'AfterFire';

		if( !bShieldUser )
			GotoState( 'AttackPistol', NextLabel );
		else
			GotoState( 'ShieldAttackPistol', NextLabel );
	}
	else if( Weapon.IsA( 'RPG' ) )
		GotoState( 'AttackRPG', NextLabel );
	else if( Weapon.IsA( 'Freezer' ) )
		GotoState( 'AttackFreezer', NextLabel );
	else if( Weapon.IsA( 'Flamethrower' ) )	
		GotoState( 'AttackFlamethrower', NextLabel );
	else if( Weapon.IsA( 'Shotgun' ) )
		GotoState( 'AttackShotgun', NextLabel );

	NextLabel = '';	
}

function ChooseMeleeAttackState()
{
	if( bSnatched )
		GotoState( 'TentacleThrust' );
	else
		GotoState( 'MeleeCombat' );
}

function PlayFightIdle( optional float TweenTime )
{
	if( TweenTime == 0.0 )
		TweenTime = 0.1;

	PlayTopAnim( 'None' );
	PlayAllAnim( 'A_FightIdle',, TweenTime, true );
}

function PlayToWaiting( optional float TweenTime )
{
	local float f;

	if( Enemy == None )
		bWalkMode = true;
	else
		bWalkMode = false;

	if( Physics == PHYS_Swimming )
	{
		PlayAllAnim( 'A_SwimStroke',, TweenTime, true );
		PlayBottomAnim( 'B_SwimKickFwrd',, TweenTime, true );
	}

	if( GetPostureState() != PS_Crouching )
	{
		if( GetSequence( 2 ) == 'b_KneelIdle' )
			PlayBottomAnim( 'None' );

		if( Weapon != None )
		{
			if( Enemy == None && !bShieldUser )
				PlayAllAnim( InactiveStance,, TweenTime, true );
			else
				PlayAllAnim( ActiveStance,, TweenTime, true );
		}
		else
			PlayAllAnim( InactiveStance,, TweenTime, true );
	}
	else if( GetPostureState() == PS_Crouching )
		PlayBottomAnim( 'B_KneelIdle',, TweenTime, true );

	if( !bShieldUser )
	{
		if( Enemy != None && GetStateName() != 'MeleeCombat' && GetStateName() != 'Acquisition' )
			PlayWeaponIdle( TweenTime );	
	}
	else
		PlayTopAnim( 'T_ShieldIdle',, TweenTime, true );
}

function PlayWeaponFire( optional float TweenTime )
{
	if( TweenTime == 0.0 )
		TweenTime = 0.1;

	if( Weapon.IsA( 'm16' ) )
		PlayTopAnim( 'T_M16Fire', 1.0, TweenTime, false, false, true );
	else if( Weapon.IsA( 'Shotgun' ) )
		PlayTopAnim( 'T_SGFire',, TweenTime, false, false, false );
	else if( Weapon.IsA( 'Pistol' ) )
		PlayTopAnim( 'T_Pistol2HandFire',, TweenTime, false, false, true );
	else if( Weapon.IsA( 'RPG' ) )
		PlayTopAnim( 'T_RPGFire',, TweenTime, false, false, false );
	else if( Weapon.IsA( 'Freezer' ) )
		PlayTopAnim( 'T_Gen2HandFireLoop',, TweenTime, false, false, true );
	else if( Weapon.IsA( 'Flamethrower' ) )
		PlayTopAnim( 'T_Gen2HandFireLoop',, TweenTime, false, false, true );
}

function PlayWeaponIdle( optional float TweenTime )
{
	if( TweenTime == 0.0 )
		TweenTime = 0.1;

	if( Weapon.IsA( 'm16' ) )
		PlayTopAnim( 'T_M16Idle',, TweenTime, true );

	else if( Weapon.IsA( 'Pistol' ) )
	{
		if( bShieldUser )
			PlayTopAnim( 'T_ShieldIdle',, TweenTime, true );
		else if( !bOneHandedPistol )
			PlayTopAnim( 'T_Pistol2HandIdle',, TweenTime, true );
		else
			PlayTopAnim( 'T_PistolIdle',, TweenTime, true );
	}

	else if( Weapon.IsA( 'Shotgun' ) )
		PlayTopAnim( 'T_SGIdle',, TweenTime, true );
	else if( Weapon.IsA( 'RPG' ) )
		PlayTopAnim( 'T_RPGIdle',, TweenTime, true );
	else if( Weapon.IsA( 'Freezer' ) )
		PlayTopAnim( 'T_Gen2HandIdle',, TweenTime, true );
	else if( Weapon.IsA( 'Flamethrower' ) )
		PlayTopAnim( 'T_Gen2HandIdle',, TweenTime, true );
}

function SetDodgeDestination()
{
	local vector X, Y, Z, HitLocation, HitNormal;
	local bool bLeft;
	local Actor HitActor;

	GetAxes( Rotation, X, Y, Z );

	// Pick a direction to try to dodge.
	if( FRand() < 0.5 )
	{
		bLeft = true;
		Y *= -1;
	}

	// Check for obstructions, if there are any then try the opposite direction.
	HitActor = Trace( HitLocation, HitNormal, Location + Y * ( 136 ), Location, true );

	if( HitActor != None )
	{
		Y *= -1;
		bLeft = !bLeft;

		HitActor = Trace( HitLocation, HitNormal, Location + Y * ( 136 ), Location, true );

		if( HitActor != None )
		{
			MoveTimer = -1.0;
			ChooseAttackState();
		}
	}

	Destination = Location + Y * ( 172 );

	if( !PointReachable( Destination ) || !CanSeeEnemyFrom( Destination ) )
	{
		NextLabel = 'Begin';
		ChooseAttackState();
		return;
	}
	
	PlayTopAnim( 'None' );
	
	if( bLeft )
		PlayAllAnim( 'A_RollLeftA',, 0.12, false );
	else
		PlayAllAnim( 'A_RollRightA',, 0.12, false );
}

// Reload weapon without playing any animations.
function HiddenReload()
{
	dnWeapon( Weapon ).AmmoLoaded = dnWeapon( Weapon ).ReloadCount;
	
	if( dnWeapon( Weapon ).AltAmmoType == dnWeapon( Weapon ).AmmoType )
		dnWeapon( Weapon ).AltAmmoLoaded = dnWeapon( Weapon ).ReloadCount;

	dnWeapon( Weapon ).AltAmmoLoaded = dnWeapon( Weapon ).AltReloadCount;
}

function SetDodgeDisabled()
{
	bDodgeSidestepDisabled = true;
	SetCallBackTimer( 2.5, false, 'SetDodgeEnabled' );
}

function SetDodgeEnabled()
{
	bDodgeSidestepDisabled = false;
}

// Spawn controller that handles the flag that controls crouching frequency.
function SetCrouchDisabled()
{
	// SetcallBackTimer( time, true/false, function name )
	// EndCallBackTimer()
	bCrouchShiftingDisabled = true;
	SetCallBackTimer( 4.0, false, 'SetCrouchEnabled' );
}

function SetCrouchEnabled()
{
	bCrouchShiftingDisabled = false;
}

function bool MustTurn( optional actor Target )
{
	//if( bKneelAtStartup )
		//return false;

	if( Target != None )
		AYaw1 = rotator( Target.Location - Location );
	else
		AYaw1 = DesiredRotation;

	AYaw2 = Rotation;
	AYaw1.Pitch = 0;
	AYaw2.Pitch = 0;

	// was 0.4
	if( VSize( vector( AYaw1 ) - vector( AYaw2 ) ) > 0.3 )
		return true;
	
	return false;
}

function PlayToStanding()
{
	if( GetPostureState() == PS_Crouching )
	{
		ChangeCollisionHeightToStanding();

		BaseEyeheight = 27;
		EyeHeight = 27;
		bCrouching = false;

		PlayBottomAnim( 'B_KneelUp',, 0.2, false );
		FinishAnim( 2 );

		bCrouchShiftingDisabled = true;

		SetCallBackTimer( 4.0, false, 'SetCrouchEnabled' );
		PlayBottomAnim( 'None' );

		bIntoCrouch = false;

		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
		Sleep( 0.15 );
		ChooseAttackState();
	}
}

function PlayToCrouch( optional bool bCrouchLow )
{
	if( bSteelSkin )
		return;

	if( GetPostureState() != PS_Crouching )
	{
		ChangeCollisionHeightToCrouching();
		StopFiring();

		BaseEyeHeight = 0;
		EyeHeight = 0;

		SetPostureState( PS_Crouching );

		if( bCrouchLow )
			PlayAllAnim( 'A_CrchIdle',, 0.35, true );
		else
			PlayBottomAnim( 'B_KneelDown',, 0.1, false );
	}
}

// Right now Showself will only be called if bIsPlayer is true. Octabrain temporarily set to bIsPlayer for testing.
event SeeMonster( actor Seen )
{
	local AIPawn SeenPawn;

	if( Seen.IsA( 'AIPawn' ) )
	{
		if( Seen == Enemy )
			ChooseAttackState();
	}
}

function FollowUse( actor Other, Pawn EventInstigator )
{
	if( GetStateName() != 'Following' )
	{
		FollowTag = EventInstigator.Tag;
		FollowActor = Other;
		TriggerFollow( EventInstigator );
	}
	else
	{
		FollowTag = '';
		FollowActor = None;
		GotoState( 'Wandering' );
	}
}

function AnimEndEx( int Channel )
{
	if ( Channel == 1 )
	{
		GetMeshInstance();

		if ( !MeshInstance.MeshChannels[Channel].bAnimLoop )
		{
			if( !bShieldUser )
				PlayTopAnim( 'None' ); // smear top channel
		}
	}
	else if ( Channel == 2 )
	{
		GetMeshInstance();

		if ( !MeshInstance.MeshChannels[Channel].bAnimLoop )
			PlayBottomAnim( 'None' ); // smear bottom channel
	}
}

function bool RegularWeapon()
{
	if( Weapon.IsA( 'Shotgun' ) )
		return false;
	
	return true;
}

function EnableSawEnemy()
{
	bSawEnemy = false;
}

/*-----------------------------------------------------------------------------
	Pain, death, and dying.
-----------------------------------------------------------------------------*/
function TakeDamage( int Damage, Pawn instigatedBy, vector hitlocation, vector momentum, class<DamageType> DamageType )
{
	local EPawnBodyPart BodyPart;
	
	Super.TakeDamage( Damage, instigatedBy, hitlocation, momentum, damagetype );
		
	StopSound( SLOT_Talk );

	if( GetStateName() != 'TransitionToCrouch' && GetControlState() != CS_Dead && !bSuffering && !bReloading && GetSequence( 0 ) != 'A_FallingRopeA' && GetSequence( 0 ) != 'A_FallGetUp' )
	{
		if( Enemy == None )
			Enemy = instigatedBy;

		/*
		if( !bSnatched && !bAggressiveToPlayer && !bSuffering )
		{
			GotoState( 'Cowering' );
			return;
		}
		*/

		if( InstigatedBy != None && !InstigatedBy.IsA( 'HumanNPC' ) )
			Enemy = InstigatedBy;

		if( bAnimatePain && !ClassIsChildOf( DamageType, class'EMPDamage' ) && PlayDamage( BodyPart, bShortPains,, Damage ) )
		{
			NextState = 'TakeHit';
			GotoState( 'TakeHit' );
		}
	}
}

function FearThisSpot( Actor aSpot, optional Pawn Instigator )
{
	local actor HitActor;
	local vector HitNormal, HitLocation;
	
	if( GetPostureState() != PS_Crouching )
	{
		if( Instigator != None )
		{
			if( !Instigator.IsA( 'HumanNPC' ) )
				Enemy = Instigator;
		}
		
		Destination = Location + 96 * Normal( Location - aSpot.Location );

		if( !PointReachable( Destination ) )
		{
			bCoverOnAcquisition = true;
			GotoState( 'NewCover' );
			return;
		}

		NotifyMovementStateChange( MS_Running, MS_Waiting );

		NextState = GetStateName();
		ThreatLocation = aSpot.Location;

		GotoState( 'Avoidance' );
	}
}

function Tick( float DeltaTime )
{
	local CoverSpot C;

	InterpolateCollisionHeight();

	Super.Tick( DeltaTime );

}

function CampingTimer()
{
	bCamping = false;

	CurrentCoverSpot.bOccupied = false;
	CurrentCoverSpot.OccupiedBy = none;
	CurrentCoverSpot = None;

	GotoState( 'Hunting' );
}

function EndContinuedFire()
{
	if( Enemy.IsA( 'AITempTarget' ) )
		Enemy.Destroy();

	Enemy = TempEnemy;
	Target = Enemy;
	TempEnemy = None;
	bContinueFireDisabled = true;

	SetCallBackTimer( 5.5, false, 'EnableContinuedFire' );

	ChooseAttackState();
}

function EnableContinuedFire()
{
	bContinueFireDisabled = false;
}

function EnemyNotVisible()
{
	local Name CurrentState;

	if( bRetreatAtStartup )
		return;

	if( TempEnemy != None )
		return;

	CurrentState = GetStateName();

	if( !bContinueFireDisabled && FRand() < 0.23 && ( CurrentState == 'AttackPistol' || CurrentState == 'AttackM16' ) && TempEnemy == None )
	{
		TempEnemy = Enemy;
		Enemy = Spawn( class'AITempTarget',,, LastSeenPos + vect( 0, 0, 32 ) );
		//Enemy.bhidden = false;

		//GotoState( 'AttackM16' );
		Disable( 'EnemyNotVisible' );
		Enable( 'SeePlayer' );
		SetCallbackTimer( 1.5, false, 'EndContinuedFire' );

		bContinueFireDisabled = true;

		ChooseAttackState();
		return;
	}

	if( MyCombatController != None )
	{
		MyCombatController.UnsetHunting( self );

		if( CurrentCoverSpot != None && CurrentCoverSpot.bIgnoreCantSee )
		{
			if( CoverController == None )
			{
				//CoverController = Spawn( class'AICoverController', self );
				if( !bCamping && CurrentCoverSpot.MaxCampTime > 0.0 )
				{
					// CoverController.MaxCampTime = CurrentCoverSpot.MaxCampTime;
					// CoverController.Target = self;
					// SetcallBackTimer( time, true/false, function name )
					// EndCallBackTimer()

					SetCallBackTimer( CurrentCoverSpot.MaxCampTime, false, 'CampingTimer' );
					bCamping = true;
				}
			}

			Disable( 'EnemyNotVisible' );

			return;
		}
		else if( MyCombatController.SetHunting( self ) )
		{
			GotoState( 'Hunting' );
		}
	}
	//else
	//if( Weapon.GottaReload() )
	//{
	//	GotoState( 'Reloading' );
	//}
	else if( /*GetPostureState() != PS_Crouching && */ !bRolling && !Weapon.GottaReload() && !bIntoCrouch )
		GotoState( 'Hunting' );
}

function bool PathClear()
{
	local int i;

	return true;
}

function Destroyed()
{
	if( Weapon != None && Weapon.IsA( 'Pistol' ) )
		Weapon.ReloadCount = Default.Weapon.ReloadCount;

	if( CurrentCoverSpot != None )
	{
		CurrentCoverSpot.bOccupied = false;
		CurrentCoverSpot.OccupiedBy = None;
	}

	Super.Destroyed();
}

function CoverSpot GetClosestCoverSpot( optional float MinDistance )
{
	local CoverSpot NP, ClosestNP;
	local actor HitActor;
	local vector HitNormal, HitLocation;

	foreach allactors( class'CoverSpot', NP )
	{
		//	if( NP.bCoverPoint || NP.bDuckPoint )
		//	{

		if( CoverTag == NP.Tag  )
		{
			if( ClosestNP == None )
			{
				if( VSize( Location - NP.Location ) > MinDistance )
					ClosestNP = NP;
			}
			else
			{
				if( VSize( NP.Location - Location ) < VSize( ClosestNP.Location - Location ) )
				{
					if( VSize( Location - ClosestNP.Location ) > MinDistance )
						ClosestNP = NP;
				}
			}	
		}
	}

	if( ClosestNP != None )
		return ClosestNP;
	else
		return None;
}

function Died( pawn Killer, class<DamageType> DamageType, vector HitLocation, optional vector Momentum )
{
//	WarnFriendsOnDeath();

	if( MyCombatController != None )
		MyCombatController.UnsetHunting( self );

	if( CurrentCoverSpot != None )
	{
		CurrentCoverSpot.bOccupied = false;
		CurrentCoverSpot.OccupiedBy = none;
	}

	Super.Died( Killer, DamageType, HitLocation );
}

function PlayAllAnim( name Sequence, optional float Rate, optional float TweenTime, optional bool bLooping )
{
	GetMeshInstance();

	if ( MeshInstance == None )
		return;

	if ( ( MeshInstance.MeshChannels[0].AnimSequence == Sequence )
	 && ( ( Sequence=='None' ) || ( IsAnimating( 0 ) ) ) )
		return; // already playing
	
	if ( Rate == 0.0 )
		Rate = 1.0; // default

	if ( TweenTime == 0.0 )
		TweenTime = -1.0; // default

	if ( bLooping )
		LoopAnim( Sequence, Rate, TweenTime );
	else
		PlayAnim( Sequence, Rate, TweenTime );
}

function PlayBottomAnim( name Sequence, optional float Rate, optional float TweenTime, optional bool bLooping, optional bool bNoCallAnimEx )
{
	GetMeshInstance();

	if ( MeshInstance == None )
		return;

	if ( ( MeshInstance.MeshChannels[2].AnimSequence == Sequence )
	 && ( ( Sequence=='None' ) || ( IsAnimating( 2 ) ) ) )
		return; // already playing

	if ( Sequence == 'None' )
	{
		DesiredBottomAnimBlend = 1.0;
		BottomAnimBlend = 0.0;

		if ( TweenTime == 0.0 )
			BottomAnimBlendRate = 5.0;
		else
			BottomAnimBlendRate = 0.5 / TweenTime;

		return; // don't actually play the none anim, we want to shut off the channel gradually, the ticking will set it to none later
	}
	else if ( MeshInstance.MeshChannels[2].AnimSequence == 'None' )
	{
		DesiredBottomAnimBlend = 0.0;
		BottomAnimBlend = 1.0;

		if ( TweenTime == 0.0 )
			BottomAnimBlendRate = 5.0;
		else
			BottomAnimBlendRate = 0.5 / TweenTime;
	}
	else
	{
		BottomAnimBlend = 0.0;
		DesiredBottomAnimBlend = 0.0;
		BottomAnimBlendRate = 1.0;
	}
	
	if ( Rate == 0.0 )
		Rate = 1.0; // default

	if ( TweenTime == 0.0 )
		TweenTime = -1.0; // default

	if ( bLooping )
		LoopAnim( Sequence, Rate, TweenTime, , 2 );
	else
		PlayAnim( Sequence, Rate, TweenTime, 2 );
}

function PlayTopAnim( name Sequence, optional float Rate, optional float TweenTime, optional bool bLooping, optional bool bNoCallAnimEx, optional bool bCanInterrupt )
{
	// // // broadcastmesssage( self$" PLAY TOP ANIM: "$Sequence );

	GetMeshInstance();

	if ( MeshInstance == None )
		return;
	
	if ( ( MeshInstance.MeshChannels[2].AnimSequence == Sequence )
	 && ( ( Sequence=='None' ) || ( IsAnimating( 2 ) ) ) )

	if ( ( MeshInstance.MeshChannels[ 1 ].AnimSequence == Sequence ) && ( ( Sequence == 'None' ) || ( IsAnimating( 1 ) ) ) && !bCanInterrupt )
		return; // already playing

	if ( Sequence== 'None' )
	{
		if ( bLaissezFaireBlending )
		{
			MeshInstance.MeshChannels[1].AnimSequence	= 'None';
			MeshInstance.MeshChannels[1].AnimBlend		= 1.0;

		}
		else
		{
			DesiredTopAnimBlend = 1.0;
			TopAnimBlend = 0.0;
			if ( TweenTime == 0.0 )
				TopAnimBlendRate = 5.0;
			else
				TopAnimBlendRate = 0.5 / TweenTime;
        
		}
		return; // don't actually play the none anim, we want to shut off the channel gradually, the ticking will set it to none later
	}
	else if ( MeshInstance.MeshChannels[1].AnimSequence == 'None' )
	{
		DesiredTopAnimBlend = 0.0;
		TopAnimBlend = 1.0;

		if ( TweenTime == 0.0 )
			TopAnimBlendRate = 5.0;
		else
			TopAnimBlendRate = 0.5 / TweenTime;
	}
	else
	{
		TopAnimBlend = 0.0;
		DesiredTopAnimBlend = 0.0;
		TopAnimBlendRate = 1.0;
	}

	if ( Rate == 0.0 )
		Rate = 1.0; // default

	if ( TweenTime == 0.0 )
		TweenTime = -1.0; // default

	if ( bLooping )
		LoopAnim( Sequence, Rate, TweenTime, , 1 );
	else
		PlayAnim( Sequence, Rate, TweenTime, 1 );
}

function TransitionCrouch()
{
	NextState = GetStateName();

	GotoState( 'TransitionToCrouch' );
}

function float GetRouteLength()
{
	local int i;
	local float TempDist;
	local float AccumulatedDist;
	local Actor LastRouteCache;

	for( i = 0; i <= 15; i++ )
	{
		if( RouteCache[ i ] != None )
		{
			if( LastRouteCache == None )
			{
				TempDist = VSize( RouteCache[ i ].Location - Location );
				AccumulatedDist = TempDist;
			}
			else
				AccumulatedDist += VSize( RouteCache[ i ].Location - LastRouteCache.Location );

			LastRouteCache = RouteCache[ i ];
		}
	}

	AccumulatedDist += VSize( LastRouteCache.Location - Destination );

	return AccumulatedDist;
}

//Finds us a NavPoint, then strafes toward it facing Enemy.
function FindNavPoint()
{
	local NavigationPoint NP, ClosestNP;
	local actor HitActor;

	if( Enemy!=None )
	{
		foreach allactors( class'NavigationPoint', NP )
		{
			if( !NP.Taken )
			{
				if( ClosestNP == None )
				{
					if( VSize( Location - NP.Location ) > 128)
						ClosestNP = NP;
				}
				else
				{
					if( VSize( NP.Location - Location ) < VSize( ClosestNP.Location - Location ))
					{
						if( VSize( Location - ClosestNP.Location ) > 128 )
							ClosestNP = NP;
					}
				}	
			}
		}

		if( ClosestNP != None )
		{
			ClosestNP.Taken = true;
			PlayToRunning();
			StrafeFacing( ClosestNP.Location, Enemy );
		}
	}
}

//Updated to force body tweening regardless of circumstances. Needs tweaking 
simulated function bool EvalHeadLook()
{
    local int bone;
    local MeshInstance minst;
	local rotator r;
	local float f;
	local vector t;
	local rotator EyeLook, HeadLook, BodyLook;
	local rotator LookRotation;
	local float HeadFactor, ChestFactor, AbdomenFactor;
	local float PitchCompensation;
  
	local int RandHeadRot;
	minst = GetMeshInstance();

    if (minst==None || GetStateName() == 'Dying' )
        return false;
	if( GetStateName() == 'ActivityControl' && MyAE != None && MyAE.bIgnoreHeadLook )
		return false;
	
	HeadLook = HeadTracking.Rotation - Rotation;
	HeadLook = Normalize(HeadLook);
	HeadLook = Slerp(HeadTracking.Weight, rot(0,0,0), HeadLook);
	r = Normalize(ClampHeadRotation(HeadTracking.DesiredRotation) - Rotation);
	EyeLook = minst.WorldToMeshRotation(EyeTracking.Rotation);
	if( bForceNoLookAround )
		EyeLook.yaw *= 0.2;
	else
		EyeLook.Yaw *= 0.125; // minimal eye movements cover large ground, so scale back rotation
	EyeLook = Slerp(EyeTracking.Weight, rot(0,0,0), EyeLook);
		LookRotation = HeadLook;

		if( bTurning )
		{
			HeadFactor = 0.45;
			ChestFactor = 0.65;
			AbdomenFactor = 0.85;
			PitchCompensation = 0.05;
		}
		else
		{
	
			HeadFactor = 0.35;
			ChestFactor = 0.65;
			AbdomenFactor = 0.85;
			PitchCompensation = 0.05;
		}
		bone = minst.BoneFindNamed('Abdomen');
		if (bone!=0)// && bCanTorsoTrack && GetStateName() != 'Idling' && GetStateName() != 'Acquisition' )
		{
			if( TempAbdomenFactor > 0.0 )
				AbdomenFactor = TempAbdomenFactor;

			r = LookRotation;
			r = rot( r.Pitch*AbdomenFactor + Abs(r.Yaw)*PitchCompensation, 0 + r.Yaw*PitchCompensation,-r.Yaw*AbdomenFactor);
			minst.BoneSetRotate(bone, r, true, true);
		}
		bone = minst.BoneFindNamed('Chest');
		if (bone!=0)// && bCanTorsoTrack && GetStateName() != 'Idling' && GetStateName() != 'Acquisition' )
		{
			if( TempChestFactor > 0.0 )
				ChestFactor = TempChestFactor;
			r = LookRotation;
			r = rot(r.Pitch*ChestFactor,0,-r.Yaw*ChestFactor);
			minst.BoneSetRotate(bone, r, true, true);
		}
		bone = minst.BoneFindNamed('Head');

		if( TempHeadFactor > 0.0 )
			HeadFactor = TempHeadFactor;
		if( GetStateName() == 'Idling' ) 
			HeadFactor = 0.85;
		if (bone!=0 )
		{
			r = LookRotation;
			r = rot( r.Pitch *HeadFactor ,0,-r.Yaw*HeadFactor);
			minst.BoneSetRotate(bone, r, true, true);
		}
	return(true);
}

function MakeLaserBeam()
{
	//Makes A laser beam. In states - function Tick() DestinationActor.SetLocation(Enemy.Location); 
	//Will update the endpoint to Enemy
	local vector HitLocation, HitNormal, EndPos;
	local actor HitActor;
	local vector ZAdjust;
	local float f, Dist;

	DestinationActor = Spawn( class'SniperPoint',Self,,Self.Location,  ); //+ ZAdjust ); // + ( RandOffset * 10 ) );
	if ( DestinationActor != None )
	{
		DestinationActor.SetCollision( false, false, false );
		LaserBeam = spawn( class'BeamSystem',Self,, Location + ( vect( 0, 0, 1 ) ) );
		if ( LaserBeam != None )
		{
			LaserBeam.SetOwner( Self );
			LaserBeam.AttachActorToParent( Self, true, true );
			LaserBeam.MountMeshItem = 'HEAD';
			LaserBeam.MountType = MOUNT_MeshBone;
			LaserBeam.SetPhysics( PHYS_MovingBrush );
			//LaserBeam.MountOrigin.X = -33;
			//LaserBeam.MountOrigin.Z = 9;
			LaserBeam.BeamTexture = texture'a_generic.beam15arc';
			LaserBeam.BeamReversePanPass = true;
			LaserBeam.BeamTexturePanX = 0.2;
			LaserBeam.BeamTexturePanY = 0.0;
			LaserBeam.BeamTextureScaleX = 1.0;
			LaserBeam.BeamTextureScaleY = 1.0;
			LaserBeam.FlipHorizontal = false;
			LaserBeam.FlipVertical = false;
			LaserBeam.SubTextureCount = 1;
			LaserBeam.Style = STY_Translucent;
			LaserBeam.TesselationLevel = 1;
			LaserBeam.MaxAmplitude = 100.0;
			LaserBeam.MaxFrequency = 50.0;
			LaserBeam.Noise = 0.0;
			LaserBeam.BeamColor.R = 255;
			LaserBeam.BeamColor.G = 0;
			LaserBeam.BeamColor.B = 0;
			LaserBeam.BeamEndColor.R = 255;
			LaserBeam.BeamEndColor.G = 0;
			LaserBeam.BeamEndColor.B = 0;
			LaserBeam.BeamStartWidth = 1.5;
			LaserBeam.BeamEndWidth = 1.5;
			LaserBeam.BeamType = BST_Straight;
			LaserBeam.DepthCued = true;
			LaserBeam.Enabled = false;
			LaserBeam.TriggerType = BSTT_None;
			LaserBeam.BeamBrokenWhen = BBW_Never;
			LaserBeam.BeamBrokenAction = BBA_TriggerOwner;
			LaserBeam.NumberDestinations = 1;
			LaserBeam.DestinationActor[0] =DestinationActor;
			//LaserBeam.DestinationOffset[0] = vect( 0, 0, 0 );
			LaserBeam.RemoteRole = ROLE_None;
			LaserBeam.BeamBrokenWhenClass = class'Trigger';
			LaserBeam.BeamBrokenIgnoreWorld = false;
			LaserBeam.VisibilityRadius=30000;
			LaserBeam.bUseViewPortForZ = false;
			LaserBeam.bIgnoreBList = true;
			bLaserBeamActive = true;
		}
	}
}

function HandleCrouching( optional bool NotKneelStartup )
{
	if( GetPostureState() == PS_Crouching )
	{		
		bIntoCrouch = true;
		PlayToStanding();
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );
		bIntoCrouch = false;
		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
		PlayWeaponIdle();
		Sleep( 0.15 );
	}
}

function HandleFiring()
{
	if( SafeToCrouch() && GetPostureState() != PS_Crouching && !MustTurn( Enemy ) && !bCrouchShiftingDisabled && FRand() < 0.6 )
	{
		TransitionCrouch();
	}
	else if( !bKneelAtStartup && !bCrouchShiftingDisabled && GetPostureState() == PS_Crouching )
	{
		HandleCrouching();
	}
	else if( !bDodgeSidestepDisabled && FRand() < 0.25 && GetPostureState() != PS_Crouching && !MustTurn( Enemy ) ) //&& VSize( Location - Enemy.Location ) > 256 )	
	{
		SetDodgeDisabled();
		GotoState( 'DodgeSideStep' );
	}

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	//Sleep( 0.11 );

	if( Weapon.GottaReload() )
	{
		// Necessary or not?
		if( CurrentCoverSpot == None && MyCombatController.CheckLastOrderTime( self ) )
		{
			GotoState( 'ControlledCombat' );
		}
		else
		{
			NextState = GetStateName();
			NextLabel = 'AfterFire';
			GotoState( 'Reloading' );
		}
	}
}

function HandleAfterFire( name NextStateName, name NextLabelName )
{
	PlayToWaiting( 0.12 );

	if( GetPostureState() != PS_Crouching && VSize( Enemy.Location - Location ) < 72 )
		ChooseMeleeAttackState();
	else if( MyCombatController != None )
	{
		if( FRand() < 0.75 && MyCombatController.CheckLastOrderTime( self ) )
		{
			GotoState( 'ControlledCombat' );
		}
		else
		{
			//Sleep( 0.12 );
			GotoState( NextStateName,NextLabelName );
		}
	}
	
	// Handle standing back up if necessary, else continue fire loop.
	if( GetPostureState() == PS_Crouching )
	{
		if( !MustTurn( Enemy ) )
		{
			NextLabelName = 'Firing';
			GotoState( NextStateName,NextLabelName );
		}
		else 
			HandleCrouching();
	}

	GotoState( NextStateName,NextLabelName );
}

function HandleBeginAttack()
{
	local PlayerPawn P;

	if( Enemy == None )
	{
		foreach allactors( class'PlayerPawn', P )
		{
			Enemy = P;
			break;
		}
	}
	
	HiddenReload();

	HeadTrackingActor = Enemy;

	if( FRand() < 0.25 && !bSteelSkin && bCanSayAttackPhrase )
	{
		SpeechCoordinator.RequestSound( self, 'RangedAttack' );
		bCanSayAttackPhrase = false;
		SetCallBackTimer( 2.0, false, 'EnableAttackPhrase' );
	}
	if( !MustTurn() )
	{
		PlayToWaiting( 0.12 );
		PlayWeaponIdle();
	}

	if( TempEnemy == None )
		Disable( 'SeePlayer' );
	else
		Enable( 'SeePlayer' );

	Enable( 'AnimEnd' );

	RotationRate.Yaw = 75000;
	DesiredRotation = rotator( HeadTrackingActor.Location - Location );

	dnWeapon( Weapon ).FireAnim.AnimSeq = '';
}

function HandleEncroached()
{
	if( VSize( Location - Enemy.Location ) < 256 && !bFixedEnemy ) //&& CanRetreat() )
	{
		HandleCrouching();
		GotoState( 'Retreat' );
	}
}

//Replicated from HumanNPC for fine tuning.
function rotator AdjustAim( float projSpeed, vector projStart, int aimerror, bool leadTarget, bool warnTarget )
{
	local rotator FireRotation, TargetLook;
	local vector FireSpot, FireDir, TargetVel;
	local float FireDist, TargetDist;
	local actor HitActor;
	local vector HitLocation, HitNormal;
	local int realYaw;
	local bool bDefendMelee, bClean;
	local float AccuracyMod;

	Skill = 1;

	if( Weapon.IsA( 'M16' ) )
		AimError = 1500;
	else
		AimError = 500;

	if ( Target == None || Target != Enemy )
		Target = Enemy;

	if ( Target == None )
	{
		bFire = 0;
		bAltFire = 0;
		return Rotation;
	}

	if ( !Target.bIsPawn )
		return rotator( Target.Location - projstart );
					
	FireSpot = Target.Location;
	TargetDist = VSize( Target.Location - Location );
	Accuracy = 0;

	if( TargetDist > 350 )
	{
		if( TargetDist < 624 )
			AccuracyMod = 11.5;
		else
			AccuracyMod = 12;
	}
	else
		AccuracyMod = 13;

	aimerror = aimerror * ( AccuracyMod - 10 *  
		( ( Target.Location - Location )/( TargetDist ) /* + ( TargetDist * 0.75 ) )*/
			Dot Normal( ( Target.Location + 1.25 * Target.Velocity ) - ( Location + Velocity ) ) ) );

	if ( ( ( projSpeed == 0 ) || ( Projspeed >= 1000000 ) ) )
	{
		// instant hit
		if ( bNovice )
			aimerror *= 0.5;
		else
			aimerror *= 0.3 + 0.19 * 0.1; // here
	}

	if ( bNovice )
	{
		if ( !bDefendMelee )
			aimerror = aimerror * ( 2.4 - 0.2 * ( 0.1 + FRand() ) ); // here

		if ( ( Level.TimeSeconds - LastPainTime < 0.2 ) || ( Physics == PHYS_Falling ) || ( Target.Physics == PHYS_Falling ) )
			aimerror *= 1.5;
	}
	else
		aimerror = aimerror * ( 1.7 - 0.4 * ( 0.1 + FRand() ) ); // here

	if ( !leadTarget || ( accuracy < 0 ) )
		aimerror -= aimerror * accuracy;

	if ( leadTarget && ( projSpeed > 0 ) )
	{
		TargetVel = Target.Velocity;

		if ( Target.Physics == PHYS_Falling )
		{
			if ( Target.Region.Zone.ZoneGravity == Target.Region.Zone.Default.ZoneGravity )
				TargetVel.Z = FMin(-160, TargetVel.Z);
			else
				TargetVel.Z = FMin(0, TargetVel.Z);
		}

		FireSpot += FMin( 1, 0.7 + 0.6 * FRand() ) * TargetVel * TargetDist / projSpeed;
		FireSpot.Z = FMin( Target.Location.Z, FireSpot.Z );

		if ( ( Target.Physics != PHYS_Falling ) && ( FRand() < 0.55 ) && ( VSize( FireSpot - ProjStart ) > 1000 ) )
		{
			TargetLook = Target.Rotation;

			if ( Target.Physics == PHYS_Walking )
				TargetLook.Pitch = 0;

			if ( ( ( Vector( TargetLook ) Dot Normal(Target.Velocity ) ) < 0.71 ) )
				bClean = false;
			else
				bClean = FastTrace( FireSpot, ProjStart );
		}
		else
			bClean = FastTrace( FireSpot, ProjStart );

		if ( !bClean )
		{
			if ( FRand() < 0.3 )
				FireSpot = Target.Location;
			else
				FireSpot = 0.5 * (FireSpot + Target.Location);
		}
	}

	bClean = false; //so will fail first check unless shooting at feet  

	if ( Target.bIsPawn && ( !bNovice || bDefendMelee ) 
		&& ( Weapon != None ) 
		&& ( Weapon.bRecommendSplashDamage || ( Weapon.bRecommendAltSplashDamage && ( bAltFire != 0 ) ) ) 
		&& ( ( ( Target.Physics == PHYS_Falling ) && ( Location.Z + 80 >= Target.Location.Z ) )
			|| ( ( Location.Z + 19 >= Target.Location.Z ) && ( bDefendMelee || ( skill > 2.5 * FRand() - 0.5 ) ) ) ) )
	{
	 	HitActor = Trace( HitLocation, HitNormal, FireSpot - vect(0,0,1) * ( Target.CollisionHeight + 6 ), FireSpot, false );
 		bClean = ( HitActor == None );

		if ( !bClean )
		{
			FireSpot = HitLocation + vect( 0, 0, 3 );
			bClean = FastTrace( FireSpot, ProjStart );
		}
		else if ( Target.Physics == PHYS_Falling )
			bClean = FastTrace( FireSpot, ProjStart );
		else
			bClean = false;
	}

	if ( !bClean )
	{
		//try middle
		FireSpot.Z = Target.Location.Z;
 		bClean = FastTrace( FireSpot, ProjStart );
	}

	if( !bClean ) 
	{
		//try head
 		FireSpot.Z = Target.Location.Z + 0.9 * Target.CollisionHeight;
 		bClean = FastTrace( FireSpot, ProjStart );
	}

	if ( !bClean && (Target == Enemy) )
	{
		FireSpot = LastSeenPos;
		if ( Location.Z >= LastSeenPos.Z )
			FireSpot.Z -= 0.7 * Enemy.CollisionHeight;

	 	HitActor = Trace( HitLocation, HitNormal, FireSpot, ProjStart, false );

		if ( HitActor != None )
		{
			FireSpot = LastSeenPos + 2 * Enemy.CollisionHeight * HitNormal;

			if ( Weapon.bSplashDamage && !bNovice )
			{
			 	HitActor = Trace( HitLocation, HitNormal, FireSpot, ProjStart, false );

				if ( HitActor != None )
					FireSpot += 2 * Enemy.CollisionHeight * HitNormal;
			}

//			if ( Weapon.RefireRate < 0.99 )
				bFire = 0;
//			if ( Weapon.AltRefireRate < 0.99 )
				bAltFire = 0;

			SetTimer( TimeBetweenAttacks, false );
		}
	}
	
	FireRotation = Rotator( FireSpot - ProjStart );
	realYaw = FireRotation.Yaw;
	aimerror = Rand( 2 * aimerror ) - aimerror;
	FireRotation.Yaw = ( FireRotation.Yaw + aimerror ) & 65535;

	if ( ( Abs( FireRotation.Yaw - ( Rotation.Yaw & 65535 ) ) > 8192 )
		&& ( Abs( FireRotation.Yaw - ( Rotation.Yaw & 65535 ) ) < 57343 ) )
	{
		if ( ( FireRotation.Yaw > Rotation.Yaw + 32768 ) || 
			( ( FireRotation.Yaw < Rotation.Yaw ) && ( FireRotation.Yaw > Rotation.Yaw - 32768 ) ) )
			FireRotation.Yaw = Rotation.Yaw - 8192;
		else
			FireRotation.Yaw = Rotation.Yaw + 8192;
	}

	FireDir = vector( FireRotation );

	// avoid shooting into wall
	FireDist = FMin(VSize( FireSpot-ProjStart ), 400 );
	FireSpot = ProjStart + FireDist * FireDir;
	HitActor = Trace( HitLocation, HitNormal, FireSpot, ProjStart, false ); 

	if ( HitActor != None )
	{
		if ( HitNormal.Z < 0.7 )
		{
			FireRotation.Yaw = ( realYaw - aimerror ) & 65535;

			if ( ( Abs( FireRotation.Yaw - ( Rotation.Yaw & 65535 ) ) > 8192 )
				&& ( Abs( FireRotation.Yaw - ( Rotation.Yaw & 65535 ) ) < 57343 ) )
			{
				if ( ( FireRotation.Yaw > Rotation.Yaw + 32768 ) || 
					(( FireRotation.Yaw < Rotation.Yaw ) && ( FireRotation.Yaw > Rotation.Yaw - 32768 ) ) )
					FireRotation.Yaw = Rotation.Yaw - 8192;
				else
					FireRotation.Yaw = Rotation.Yaw + 8192;
			}

			FireDir = vector( FireRotation );
			FireSpot = ProjStart + FireDist * FireDir;
			HitActor = Trace( HitLocation, HitNormal, FireSpot, ProjStart, false ); 
		}

		if ( HitActor != None )
		{
			FireSpot += HitNormal * 2 * Target.CollisionHeight;
			if ( !bNovice )
			{
				HitActor = Trace( HitLocation, HitNormal, FireSpot, ProjStart, false );

				if ( HitActor != None )
					FireSpot += Target.CollisionHeight * HitNormal; 
			}

			FireDir = Normal( FireSpot - ProjStart );
			FireRotation = rotator( FireDir );		
		}
	}

	if ( warnTarget && ( Pawn( Target ) != None ) ) 
		Pawn( Target ).WarnTarget( self, projSpeed, FireDir ); 

	//viewRotation = FireRotation;			
	return FireRotation;
}

function HandleSeeMonster( actor SeenMonster )
{
	if( SeenMonster.IsA( 'AIPawn' ) && !self.bAggressiveToPlayer )
	{
		if(HumanNPC( SeenMonster ).bAggressiveToPlayer)
		{
			HeadTrackingActor = SeenMonster;
			Enemy = SeenMonster;
			TurnToward( SeenMonster );
			//Disable('SeeMonster');

			if( FRand() >= 0.25 )
				SpeechCoordinator.RequestSound( self, 'SeeEnemy' );

			//GotoState( 'Acquisition' );
			ChooseAttackState();
		}
	}
}

function bool CloseEnough()
{
	if( VSize( Location - FollowActor.Location ) <= FollowOffset )
		return true;
	else
		return false;
}

/*-----------------------------------------------------------------------------
	Startup initial state 
-----------------------------------------------------------------------------*/
auto state StartUp
{
	function BeginState()
	{
		bCanFire = true;
		bCanSpeak = true;

		SetMovementPhysics(); 

		if( Physics == PHYS_Walking )
			SetPhysics( PHYS_Falling );

		bWalkMode = true;
		bShortPains = false;
		GroundSpeed = Default.GroundSpeed * 0.5;
	}

Begin:

	// WaitForLanding();

	PlayToWaiting();

	if( bKneelAtStartup )
	{
		bIntoCrouch = true;
		SetPostureState( PS_Crouching );

		bCrouchShiftingDisabled = true;

		PlayToCrouch();
		FinishAnim( 2 );

		bIntoCrouch = false;

		SetCrouchDisabled();
		PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	}

	if( bVisiblySnatched )
	{
		//Sleep( 1.0 );
		bSnatchedAtStartup = true;

		GotoState( 'SnatchedEffects' );

		bUseSnatchedEffects = false;
		bUseSnatchedEffectsDone = true;

		WhatToDoNext( '','' );
	}
	else
	{
		WhatToDoNext( '', '' );
	}
}

/*-----------------------------------------------------------------------------
	Attacking state 
-----------------------------------------------------------------------------*/
state Attacking
{
	function BeginState()
	{
		ChooseAttackState();
		Enable( 'EnemyNotVisible' );
	}
}

/*-----------------------------------------------------------------------------
	Idling state.
-----------------------------------------------------------------------------*/
state Idling
{
	ignores HitWall, SeeMonster;

 	function BeginState()
	{
		EnableHeadTracking( true );
		EnableEyeTracking( true );
		Disable( 'SeeMonster' );
		Enable( 'SeePlayer' );
		Disable( 'EnemyNotVisible' );
	}

	function Used( actor Other, Pawn EventInstigator )
	{
		if( bCompanion )
			FollowUse( Other, EventInstigator );
		else
			Super.Used( Other, EventInstigator );

	}
	function EndState()
	{
		PeripheralVision = -1.0;
	}

	function PlayIdlingAnimation()
	{
		PlayAllAnim( InitialIdlingAnim,, 0.1, true );
	}

	// Prevent Friendly EDF from attacking the player if they shoot or damage things around them.
	function HearNoise(float Loudness, Actor NoiseMaker)
	{
		local vector OldLastSeenPos;
		
		if( NoiseMaker.IsA( 'HITPACKAGE_Level' ) )
		{
			bCanTorsoTrack = true;
			HeadTrackingActor = NoiseMaker;

			NoiseInstigator = NoiseMaker.Instigator;
			if( NoiseInstigator.IsA( 'PlayerPawn' ) && bAggressiveToPlayer )
			{
				Enemy = NoiseInstigator;
				if( MyCombatController == None )
					GotoState( 'Reacting' );
				else
					GotoState( 'WaitingForEnemy' );

				return;
			}
		}

		if( NoiseMaker.IsA( 'LaserMine' ) && !LaserMine( NoiseMaker ).bNPCsIgnoreMe && Loudness == 0.5 && !LineOfSightTo( NoiseMaker ) )
		{
			SuspiciousActor = NoiseMaker;
			GotoState( 'Investigating' );
			return;
		}

		if( bAggressiveToPlayer && NoiseMaker.IsA( 'PlayerPawn' ) || ( bAggressiveToPlayer && NoiseMaker.Instigator.IsA( 'PlayerPawn' ) ) )
		{
			Enemy = NoiseMaker.Instigator;
			if( Enemy != None )
				GotoState( 'Attacking' );
		}
	}

	function SeePlayer( actor SeenPlayer )
	{
		local float Dist;

		if( !bPatrolled && bPatrolIgnoreSeePlayer )
			return;

		if( bForcedAttack && Enemy != None )
			return;

		// Invisiblilty support.
		if( Pawn( SeenPlayer ) != None && Pawn( SeenPlayer ).Visibility <= 0 )
			return;

		if( bFixedEnemy )
			return;
		
		if( SeenPlayer.IsA( 'PlayerPawn' ) )
		{
			Dist = VSize( Location - SeenPlayer.Location );

			if( bAggressiveToPlayer )
			{
				if( Dist > AggressionDistance )
					return;

				Enemy = SeenPlayer;
	
				GotoState( 'Acquisition' );

				return;
			}
			// Sneaky attacks (only if they cannot be seen). Necessary for Grunts, or not?
			else if( bSnatched && !bAggressiveToPlayer )
			{
				if( Dist <= AggroSnatchDistance )
				{
					if( !PlayerCanSeeMe()  )
					{
						Disable( 'SeePlayer' );

						Enemy = SeenPlayer;
						
						NextState = 'Attacking';
						bAggressiveToPlayer = true;

						GotoState( 'SnatchedEffects' );
					}
				}
			}
		}
	}

EnemyDead:

	PlayTopAnim( 'None' );
	HandleCrouching();
	Goto( 'Begin' );

Acquisition:

	Sleep( 0.15 );
	PlayWeaponIdle( 0.12 );
	ChooseAttackState();

Begin:

	if( GetPostureState() == PS_Crouching && !bKneelAtStartup )
		HandleCrouching();

	//bKneelAtStartup = false;
	Enable( 'SeePlayer' );

	if( HateTag != '' )
		TriggerHate();

	StopMoving();
	PlayToWaiting( 0.2 );
	Disable( 'SeeMonster' );

	if( InitialIdlingAnim != '' )
	{	
		PlayIdlingAnimation();
		if( !bReuseIdlingAnim )
			InitialIdlingAnim = '';
	}

	if( bFixedEnemy )
	{
		Sleep( 0.15 );
		bFixedEnemy = false;
		//GotoState( 'Attacking' );
		ChooseAttackState();
	}

	if( bStrafeRightOnSpawn || bStrafeLeftOnSpawn )
	{
		if( !bSteelSkin && SpeechCoordinator != None )
			SpeechCoordinator.RequestSound( self, 'Hunting' );

		GotoState( 'DodgeSideStep' );
	}
	else if( bRollRightOnSpawn || bRollLeftOnSpawn )
	{
		if( !bSteelSkin && SpeechCoordinator != None )
			SpeechCoordinator.RequestSound( self, 'Hunting' );

		GotoState( 'DodgeRoll' );
	}
	else if( !bPatrolled && !bRetreatAtStartup )
	{
		if( NPCOrders == ORDERS_Patrol )
		{
			GotoState( 'Patrolling' );
			bPatrolled = true;
		}
	}

IdleLoop:
	Sleep( 1.0 + Rand( 2 ) );

	if( FRand() < 0.75 )
	{
		if( !bSteelSkin )
			SpeechCoordinator.RequestSound( self, 'Idling' );
	}

	Sleep( 3.0 );
	Goto( 'IdleLoop' );
}

state Reacting
{
	ignores HearNoise, EnemyNotVisible;

Begin:
	Sleep( 0.5 );
	GotoState( 'Acquisition' );
}

/*-----------------------------------------------------------------------------
	Acquisition state. 
-----------------------------------------------------------------------------*/
state Acquisition
{
	ignores SeePlayer, SawEnemy, SeeMonster;

	function BeginState()
	{
		if( Enemy != None )
			HeadTrackingActor = Enemy;

		if( !bSteelSkin )
			SpeechCoordinator.RequestSound( self, 'Acquisition' );
	}

	function Timer( optional int TimerNum )
	{
		ChooseAttackState();
	}

Begin:

	StopMoving();
	TurnToward( Enemy );
	PlayToWaiting( 0.12 );
	Sleep( 0.12 );
	PlayWeaponIdle( 0.12 );
	//Sleep( PreAcquisitionDelay );

	if( MyCombatController != None )
		MyCombatController.WarnFriends( self, Enemy );

	if( bRetreatAtStartup )
		GotoState( 'Retreat' );

	if( bCoverOnAcquisition )
		GotoState( 'NewCover' );

	if( AcquisitionSound != None )
		PlaySound( AcquisitionSound, SLOT_Talk,,,,,true );
	else
		ChooseAttackState();

	SetTimer( GetSoundDuration( AcquisitionSound )+ 0.25, false );

	if( AcquisitionTopAnim != 'None' )
		PlayTopAnim( AcquisitionTopAnim,, 0.1, false );

	if( AcquisitionBottomAnim != 'None' )
		PlayBottomAnim( AcquisitionBottomAnim,, 0.1, false );

	if( AcquisitionAllAnim != 'None' )
		PlayAllAnim( AcquisitionAllAnim,, 0.1, bLoopAcquisitionAnim );
}

/*-----------------------------------------------------------------------------
	Reloading state. 
-----------------------------------------------------------------------------*/
state Reloading
{
	ignores EnemyNotVisible, SeeMonster;

	function BeginState()
	{
		HeadTrackingActor = None;
		bReloading = true;
	}

	function EndState()
	{
		HeadTrackingActor = Enemy;
		bReloading = false;
	}

	function AnimEndEx( int Channel )
	{
		if( Channel == 1 )
		{
			if( GetSequence( 1 ) == 'T_SGReloadRaise' )
				PlayTopAnim( dnWeapon( Weapon ).ReloadLoopAnim.AnimSeq,, 0.1 );

			else if( GetSequence( 1 ) == 'T_SGReloadLoop' )
			{
				SGReloadCount++;

				if( SGReloadCount < 7 )
					PlayTopAnim( dnWeapon( Weapon ).ReloadLoopAnim.AnimSeq,, 0.1 );
				else
				{
					SGReloadCount = 0;

					PlayTopAnim( dnWeapon( Weapon ).ReloadStopAnim.AnimSeq,, 0.1 );
					GotoState( 'Reloading', 'DoneSGReload' );
				}
			}
		}
	}

DoneSGReload:

	Disable( 'AnimEnd' );
	dnWeapon( Weapon ).ReloadAll( Weapon.AmmoLoaded ); //GotoState( 'Reloading' );
	FinishAnim( 1 );
	ChooseAttackState();

Begin:

	if( MyCombatController != None && !bGottaReload )
	{
		bGottaReload = true;
		MyCombatController.EncroachedGrunt( CurrentCoverSpot, self, true );
	}

	bGottaReload = false;

	if( GetSequence( 2 ) != '' && GetSequence( 2 ) != 'B_KneelIdle' )
		PlayBottomAnim( 'None' );

	if( RegularWeapon() )
	{
		if( !bShieldUser )
			PlayTopAnim( dnWeapon( Weapon ).ReloadStartAnim.AnimSeq,, 0.1 );

		dnWeapon( Weapon ).AmmoType.AddAmmo( 9999, 0 );

		if( !bShieldUser )
			FinishAnim( 1 );

		if( Pistol( Weapon ) != None )
			Weapon.AmmoLoaded = 8;
		else
			Weapon.AmmoLoaded = 50;

		bReloading = false;

		ChooseAttackState( 'AfterFire' );
	}
	else
	{
		//Enable( 'AnimEnd' );
		//Enable( 'AnimEndEx' );

		PlayTopAnim( dnWeapon( Weapon ).ReloadStartAnim.AnimSeq,, 0.1 );
		FinishAnim( 1 );

		While( SGReloadCount < 7 )
		{
			PlayTopAnim( dnWeapon( Weapon ).ReloadLoopAnim.AnimSeq,, 0.1 );
			FinishAnim( 1 );
			SGReloadCount++;
		}

		SGReloadCount = 0;

		PlayTopAnim( dnWeapon( Weapon ).ReloadStopAnim.AnimSeq,, 0.1 );
		dnWeapon( Weapon ).ReloadAll( Weapon.AmmoLoaded );
		FinishAnim( 1 );
		PlayWeaponIdle( 0.12 );
		Sleep( 0.12 );
		ChooseAttackState();
	}
}


/*-----------------------------------------------------------------------------
	Attack state and weapon specific attack substates.
-----------------------------------------------------------------------------*/
state Attack
{
	//CanRetreat now checks in multiple other directions. Slower, but gives us more to work with.
	function bool CanRetreat()
	{
		local actor HitActor;
		local vector HitNormal, HitLocation, X, Y, Z;

		GetAxes( rotator( Enemy.Location - Location ), X, Y, Z );
		HitActor = Trace( HitLocation, HitNormal, Location + ( -64 * X ), Location, true );
		if( HitActor == None )
			return true;
		else
		{
			HitActor = Trace( HitLocation, HitNormal, Location + ( -64 * Y ), Location, true );
			if( HitActor == None )
				return true;
			else
			{
				HitActor = Trace( HitLocation, HitNormal, Location + ( 64 * Y ), Location, true );
				if( HitActor == None )
					return true;
			}
				
		}

		if( HitActor != None )
			return false;		
	}

	function BeginState()
	{ 
		HeadTrackingActor = Enemy;
		dnWeapon( Weapon ).FireAnim.AnimSeq = '';
	}

	function AnimEnd()
	{
		Super.AnimEnd();
	}

	function AnimEndEx( int Channel )
	{
		if( Channel == 0 && GetSequence( 0 ) == 'A_RollRightA' )
			PlayWeaponIdle();
		if( Channel == 1 && GetSequence( 0 ) != 'A_RollRightA' )
			PlayWeaponIdle();
	}

	function PlayToWaiting( optional float TweenTime )
	{
		if( GetSequence( 2 ) == 'B_StepLeft' || GetSequence( 2 ) == 'B_StepRight' ) 
			PlayBottomAnim( 'None' );
		else
			Super.PlayToWaiting( TweenTime );
	}

	function Tick( float DeltaTime )
	{
		local rotator Yaw1, Yaw2;

		if( bIsTurning && !bKneelAtStartup && GetPostureState() != PS_Crouching )
		{
			if( HeadTrackingActor == None )
				HeadTrackingActor = Enemy;

			TurnDestination = HeadTrackingActor.Location;
			
			if( VSize( vector( AYaw1 ) - vector( AYaw2 ) ) > 0.4 )
			{
				if( ( rotator( TurnDestination - Location ) - Rotation).Yaw < 0)
				{
					if( GetSequence( 2 ) != 'B_StepLeft' )
						PlayBottomAnim( 'B_StepLeft', 1.55, 0.2, true );
				}
				else
				{
					if( GetSequence( 2 ) != 'B_StepRight' )
						PlayBottomAnim( 'B_StepRight', 1.55, 0.2, true );
				}
			}
			else if( GetSequence( 2 ) == 'B_StepLeft' || GetSequence( 2 ) == 'B_StepRight' )
				GotoState( GetStateName(), 'DoneTurn' );
		}

		Global.Tick( DeltaTime );
	}

CoverEvaluation:

	if( bAtCoverPoint )
	{
		if( !EvaluateCoverPoint( MyCoverPoint ) )
			GotoState( 'NewCover' );

		if( PostureState == PS_Standing && MyCoverPoint.bExitWhenClose )
		{
			if( VSize( Location - Enemy.Location ) < 72 )
			{
				bAtCoverPoint = false;
				bAtDuckPoint = false;
				bCoverOnAcquisition = true;

				GotoState( 'NewCover' );
			}
		}

	}

	if( bAtDuckPoint )
	{
		HandleCrouching();
		if( !bCrouchShiftingDisabled )
			HandleCrouching();

	}

	if( bAtCoverPoint && MyCoverPoint.bExitOnDistance )
	{
		if( VSize( Location - Enemy.Location ) > MyCoverPoint.ExitDistance )
		{
			bAtCoverPoint = false;
			GotoState( 'Hunting' );
		}
	}

	if( !bFixedPosition && !bAtDuckPoint && FRand() < 0.3 && !bAtCoverPoint )
	{
		bNoPain = true;

		HandleCrouching();

		GotoState( 'NewCover' );
	}

	ChooseAttackState();
	
StandUp:

	if( !bKneelAtStartup )
		HandleCrouching();

	ChooseAttackState();

Begin:

}

	function EnableAttackPhrase()
	{
		bCanSayAttackPhrase = true;
	}

	function bool SafeToCrouch()
	{
		local float Dist;

		if( VSize( Location - Enemy.Location ) < 190 )
			return false;

		return true;
	}

/*-----------------------------------------------------------------------------
	Attack state: Pistol 
-----------------------------------------------------------------------------*/
state AttackPistol extends Attack
{
	function SeePlayer( actor Seen )
	{
		if( TempEnemy != None )
		{
			if( Enemy.IsA( 'AITempTarget' ) )
				Enemy.Destroy();

			Enemy = Seen;
			Target = Seen;
			TempEnemy = None;
			Disable( 'SeePlayer' );
			Enable( 'EnemyNotVisible' );
		}
		Super.SeePlayer( Seen );
	}


	function Bump( actor Other )
	{
		if( PlayerPawn( Other ) != None )
		{
			//MyCombatController.EncroachedGrunt( CurrentCoverSpot, self );
			//Disable( 'Bump' );
			ChooseMeleeAttackState();
		}
	}

	function BeginState()
	{
		PlayToWaiting( 0.12 );
		Super.BeginState();
	}

Begin:

	HandleBeginAttack();

Turning:

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	if( !IsAnimating( 1 ) )
	{
		StopFiring();

		if( !IsAnimating( 0 ) )
			PlayToWaiting( 0.12 );

		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );
	}

	DesiredRotation = rotator( HeadTrackingActor.Location - Location );

	if( MustTurn() )
	{
		StopFiring();
		//Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}
	else
		bReadyToAttack = true;

	if( GetSequence( 1 ) == '' )
	{
		PlayWeaponIdle();
		Sleep( 0.5 );
	}

DoneTurn:

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	StopFiring();

	/*	
	if( !bKneelAtStartup && GetPostureState() == PS_Crouching )
	{
		bIntoCrouch = true;
		broadcastmessage( "PLAYTOSTAND 1" );
		PlayToStanding();
		FinishAnim( 2 );
		bIntoCrouch = false;
		SetPostureState( PS_Standing );

		PlayToWaiting( 0.35 );
		Sleep( 0.15 );
	}
	*/

	bIsTurning = false;
	Sleep( 0.25 );

Firing:

	HandleFiring();
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.24;
	PlayWeaponIdle();
	Disable( 'AnimEnd' );
	PlayTopAnim( 'T_Pistol2HandFire',, 0.1, false, false, false );
	PlayRangedAttack();

	Weapon.ClientSideEffects( false );

	StopFiring();
	FinishAnim( 1 );
	PlayWeaponIdle( 0.12 );
	Enable( 'AnimEnd' );
	Sleep( 0.1 + ( FRand() * 0.1 ) );
	Goto('AfterFire');

AfterFire:

	//NextState = GetStateName();
	//NextLabel = 'Begin';
	HandleEncroached();
	HandleAfterFire( GetStateName() ,'Begin' );
}


/*-----------------------------------------------------------------------------
	Attack state: M16 
-----------------------------------------------------------------------------*/
state AttackM16 extends Attack
{
	//ignores SeePlayer;
	function SeePlayer( actor Seen )
	{
		if( TempEnemy != None )
		{
			if( Enemy.IsA( 'AITempTarget' ) )
				Enemy.Destroy();


			Enemy = Seen;
			Target = Seen;
			TempEnemy = None;

			Disable( 'SeePlayer' );
			Enable( 'EnemyNotVisible' );
		}

		Super.SeePlayer( Seen );
	}

	function BeginState()
	{}

	function EndState()
	{
		if( FireController != None )
			FireController.Destroy();
	}

StandUp:

	if( !bKneelAtStartup )
		HandleCrouching();

	ChooseAttackState();

DoneTurn:

	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );

	bIsTurning = false;

Begin:

	HandleBeginAttack();

Turning:

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	if( !IsAnimating( 1 ) )
	{
		StopFiring();	
		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );
	}

	if( MustTurn( Enemy ) )
	{
		//Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

Firing:

	HandleFiring();
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.1;
	//PlayTopAnim( 'T_M16Fire', 6, 0.1, false, false, true ); //Removed for now. Looks better this way imo.
	PlayRangedAttack();
	Sleep( 0.65 ); //Fixes firing. Makes it bursty.

	bFire = 0;

	if( FRand() < 0.25 )
		Sleep( 0.65 );
	else
		Sleep( 0.13 );

AfterFire:

	HandleEncroached();
	HandleAfterFire( GetStateName() ,'Begin' );
}

/*-----------------------------------------------------------------------------
	Attack state: Shotgun 
-----------------------------------------------------------------------------*/
state AttackShotgun extends Attack
{

Begin:

	Weapon.bInterruptFire = true;
	Enable( 'AnimEnd' );
	RotationRate.Yaw = 80000;
	DesiredRotation = rotator( HeadTrackingActor.Location - Location );
	dnWeapon( Weapon ).FireAnim.AnimSeq = '';

Turning:

	if( GetPostureState() == PS_Crouching )
		Goto( 'AfterFire' );

	if( GetSequence( 1 ) == '' )
	{
		StopFiring();	
		PlayTopAnim( 'T_SGIdle',, 0.12, true );
		Sleep( 1.0 );
	}

	if( MustTurn() )
	{
		StopFiring();
		Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

	if( GetSequence( 1 ) == '' )
	{
		PlayWeaponIdle();
		Sleep( 1.0 );
	}

DoneTurn:

	StopFiring();
	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );

	bIsTurning = false;

	Sleep( 0.5 );

Firing:

	if( !MustTurn() )
	{
		dnWeapon( Weapon ).FireAnim.AnimTween = 0.14;
		PlayWeaponIdle();
		PlayTopAnim( 'T_SGFire',, 0.1, false, false, false );
		PlayRangedAttack();
		//Weapon.ClientSideEffects( false );
		//Weapon.AmmoLoaded -= 1;
		Sleep( 1.5 );
		PlayWeaponIdle();
		StopFiring();
	}

	if( Weapon.GottaReload() ) 
	{
		StopFiring();

		NextState = GetStateName();
		NextLabel = 'AfterFire';

		GotoState( 'Reloading' );
	}

AfterFire:

	// Handle crouching.
	if( !MustTurn( Enemy ) && FRand() < 0.2 && GetPostureState() != PS_Crouching && !bCrouchShiftingDisabled )
	{
		bCrouchShiftingDisabled = true;

		PlayToCrouch();
		FinishAnim( 2 );
		PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	}

	// Handle standing back up if necessary, else continue fire loop.
	if( GetPostureState() == PS_Crouching )
	{
		if( !MustTurn( Enemy ) )
			Goto( 'Firing' );
		else 
			HandleCrouching();
	}
	// Handle random side-to-side dodging.
	else if( !MustTurn( Enemy ) && FRand() < 0.2 && VSize( Location - Enemy.Location ) > 356 )
	{
		HeadTrackingActor = None;

		Disable( 'AnimEnd' );

		bRotateToDesired = false;

		SetDodgeDestination();
		Sleep( 0.1 );
		StrafeTo( Destination, Enemy.Location, 0.5 );
		FinishAnim( 0 );
		StopMoving();
		PlayWeaponIdle();
		PlayToWaiting( 0.14 );
		Sleep( 0.12 );
		Enable( 'AnimEnd' );

		HeadTrackingActor = Enemy;
		bRotateToDesired = true;

		Sleep( 0.25 );
	}

	if( Weapon.GottaReload() ) 
	{
		StopFiring();

		NextState = GetStateName();
		NextLabel = 'AfterFire';

		GotoState( 'Reloading' );
	}

	if( FRand() < 0.23 && VSize( Location - Enemy.Location ) < 256 && GetPostureState() != PS_Crouching && CanRetreat() )
		GotoState( 'Retreat' );

	Goto( 'Begin' );
}

/*-----------------------------------------------------------------------------
	Attack state: RPG (USES MODIFIED M16 CODE AS A PLACEHOLDER) 
-----------------------------------------------------------------------------*/
state AttackRPG extends Attack
{
	//ignores SeePlayer;
	function SeePlayer( actor Seen )
	{
		if( TempEnemy != None )
		{
			if( Enemy.IsA( 'AITempTarget' ) )
				Enemy.Destroy();

			Enemy = Seen;
			Target = Seen;
			TempEnemy = None;
			Disable( 'SeePlayer' );
			Enable( 'EnemyNotVisible' );
		}

		Super.SeePlayer( Seen );
	}

	function BeginState()
	{}

	function EndState()
	{
		if( FireController != None )
			FireController.Destroy();
	}

StandUp:

	if( !bKneelAtStartup )
		HandleCrouching();

	ChooseAttackState();

DoneTurn:

	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );
	bIsTurning = false;

Begin:

	HandleBeginAttack();

Turning:

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	if( !IsAnimating( 1 ) )
	{
		StopFiring();	
		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );

	}

	if( MustTurn( Enemy ) )
	{
		//Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

Firing:

	HandleFiring();
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.1;
	PlayTopAnim( 'T_RPGFire', 1, 0.1, false, false, false );
	PlayRangedAttack();

	bFire = 0;

	if( FRand() < 0.25 )
		Sleep( 0.65 );
	else
		Sleep( 0.13 );

AfterFire:

	HandleEncroached();
	HandleAfterFire( GetStateName() ,'Begin' );
}


/*-----------------------------------------------------------------------------
	Attack state: Freezer (USES MODIFIED M16 CODE AS A PLACEHOLDER) 
-----------------------------------------------------------------------------*/
state AttackFreezer extends Attack
{
	//ignores SeePlayer;
	function SeePlayer( actor Seen )
	{
		if( TempEnemy != None )
		{
			if( Enemy.IsA( 'AITempTarget' ) )
				Enemy.Destroy();

			Enemy = Seen;
			Target = Seen;
			TempEnemy = None;

			Disable( 'SeePlayer' );
			Enable( 'EnemyNotVisible' );
		}

		Super.SeePlayer( Seen );
	}

	function BeginState()
	{}

	function EndState()
	{
		if( FireController != None )
			FireController.Destroy();
	}

StandUp:

	if( !bKneelAtStartup )
		HandleCrouching();

	ChooseAttackState();

DoneTurn:

	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );
	bIsTurning = false;

Begin:

	HandleBeginAttack();

Turning:

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	if( !IsAnimating( 1 ) )
	{
		StopFiring();	
		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );
	}

	if( MustTurn( Enemy ) )
	{
		//Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

Firing:

	HandleFiring();
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.1;
	PlayTopAnim( 'T_Gen2HandFireLoop', 6, 0.1, false, false, true );
	PlayRangedAttack();

	bFire = 0;

	if( FRand() < 0.25 )
		Sleep( 0.65 );
	else
		Sleep( 0.13 );

AfterFire:

	HandleEncroached();
	HandleAfterFire( GetStateName() ,'Begin' );
}

/*-----------------------------------------------------------------------------
	Attack state: Flamethrower (USES MODIFIED M16 CODE AS A PLACEHOLDER)
-----------------------------------------------------------------------------*/
state AttackFlamethrower extends Attack
{
	//ignores SeePlayer;
	function SeePlayer( actor Seen )
	{
		if( TempEnemy != None )
		{
			if( Enemy.IsA( 'AITempTarget' ) )
				Enemy.Destroy();

			Enemy = Seen;
			Target = Seen;
			TempEnemy = None;

			Disable( 'SeePlayer' );
			Enable( 'EnemyNotVisible' );
		}

		Super.SeePlayer( Seen );
	}

	function BeginState()
	{}

	function EndState()
	{
		if( FireController != None )
			FireController.Destroy();
	}

StandUp:

	if( !bKneelAtStartup )
		HandleCrouching();

	ChooseAttackState();

DoneTurn:

	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );
	bIsTurning = false;

Begin:

	HandleBeginAttack();

Turning:

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	if( !IsAnimating( 1 ) )
	{
		StopFiring();	
		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );

	}

	if( MustTurn( Enemy ) )
	{
		//Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

Firing:

	HandleFiring();
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.1;
	PlayTopAnim( 'T_Gen2HandFireLoop', 1, 0.1, false, false, true );
	PlayRangedAttack();

	bFire = 0;

	if( FRand() < 0.25 )
		Sleep( 0.65 );
	else
		Sleep( 0.13 );

AfterFire:

	HandleEncroached();
	HandleAfterFire( GetStateName() ,'Begin' );
}

/*-----------------------------------------------------------------------------
	TakeHit state.
-----------------------------------------------------------------------------*/
state TakeHit 
{
	ignores seeplayer, hearnoise, bump, hitwall;

	
	function TakeDamage( int Damage, Pawn instigatedBy, Vector hitlocation, 
						Vector momentum, class<DamageType> DamageType)
	{
		if( bNPCInvulnerable )
			return;

		Super.TakeDamage(Damage, instigatedBy, hitlocation, momentum, damageType);
	}
	
	
	function Landed(vector HitNormal)
	{
		if (Velocity.Z < -1.4 * JumpZ)
			MakeNoise(-0.5 * Velocity.Z/(FMax(JumpZ, 150.0)));
		bJustLanded = true;
	}

	function Timer( optional int TimerNum )
	{
		bReadyToAttack = true;
	}

	function BeginState()
	{
		//bCanTorsoTrack = false;
		if ( ( NextState == 'TacticalTest' ) && ( Region.Zone.ZoneGravity.Z > Region.Zone.Default.ZoneGravity.Z ) )
			Destination = location;

		HeadTrackingActor = None;
	}
		
	function EndState()
	{
		//bCanTorsoTrack = true;
		if( TestFocus != None )
			TestFocus.Destroy();

		HeadTrackingActor = Enemy;

		if( FireController != None )
			FireController.Destroy();
		//	HeadTrackingActor = Enemy;
	}

Begin:
	
	StopMoving();
	WaitForLanding();

	if( bRetreatAtStartup )
	{
		bRetreatAtStartup = false;
		bRotateToEnemy = false;
		SetAutoFireOff();
	}

	StopFiring();
	bIsTurning = false;

	SpeechCoordinator.RequestSound( self, 'Pain' );
	AimAdjust = 10000;

	if( NextState != 'Reloading' )
		NextState = 'Attacking';
	
	if( IsAnimating( 3 ) )
	{
		FinishAnim( 3 );
		PlaySpecialAnim( 'None' );
	}
	else
		FinishAnim( 0 );

	PlayToWaiting( 0.12 );
	StopMoving();

	if( Shotgun( Weapon ) != None )
	{
		PlayToWaiting( 0.22 );
		PlayWeaponIdle( 0.22 );
		Sleep( 0.25 + ( FRand() * 0.2 ) );
	}

	if( bArmless  )
		SwitchToWeapon( ChooseBestWeapon() );

	bAnimatePain = false;
	SetCallBackTimer( 3.5, false, 'EnablePainAnims' );

	AimAdjust = 0;
	//ChooseAttackState( 'Begin', true );
	ChooseAttackState();
}

/*-----------------------------------------------------------------------------
	Hunting State. 
-----------------------------------------------------------------------------*/
state Hunting
{
	ignores EnemyNotVisible, SeePlayer; 


	/* MayFall() called by engine physics if walking and bCanJump, and
		is about to go off a ledge.  Pawn has opportunity (by setting 
		bCanJump to false) to avoid fall
	*/
	
	/*
	function MayFall()
	{
		bCanJump = true;
		bCanEmergencyJump = false;
		JumpZ = 250;
	}
	*/
	
	function Bump( actor Other )
	{
		local vector VelDir, OtherDir;
		local float speed, dist;
		local Pawn P,M;
		local bool bDestinationObstructed, bAmLeader;
		local int num;

		MoveTimer = -1.0;
		PlayToWaiting();

		/*
		speed = VSize(Velocity);
		if ( speed > 1 )
		{
			VelDir = Velocity/speed;
			VelDir.Z = 0;
			OtherDir = Other.Location - Location;
			OtherDir.Z = 0;
			OtherDir = Normal(OtherDir);
			if ( (VelDir Dot OtherDir) > 0.8 )
			{
				if ( Pawn(Other) == None )
				{
					MoveTimer = -1.0;	
					HitWall(-1 * OtherDir, Other);
				} 
				Velocity.X = VelDir.Y;
				Velocity.Y = -1 * VelDir.X;
				Velocity *= FMax(speed, 280);
			}
		} 
		*/
	
		//Disable('Bump');
	}

	/*
	function SeePlayer(Actor SeenPlayer)
	{
		if( bAggressiveToPlayer )
		{
			if(	IsLimping() )
			{
				GotoState( 'Hunting', 'EnemySeen' );
				Disable( 'SeePlayer' );
			}
		}
	}	
	*/	
	function MayFall()
	{
		bCanJump = ( ( ( MoveTarget != None ) 
					&& ( ( MoveTarget.Physics != PHYS_Falling ) || !MoveTarget.IsA( 'Inventory' ) ) )
					|| PointReachable( Destination ) );
	}

	function bool CheckBumpAttack( Pawn Other )
	{
		if( Other.bSnatched != bSnatched )
		{
			SetEnemy( Other );
			if ( Enemy == Other )
			{
				bReadyToAttack = true;
				LastSeenTime = Level.TimeSeconds;
				LastSeenPos = Enemy.Location;
	
				ChooseAttackState();
				return true;
			}
		}

		return false;
	}
	
	function SetFall()
	{
		NextState = 'Hunting'; 
		NextLabel = 'AfterFall';
	}

	event SawEnemy()
	{
		// HERE
		if( CurrentCoverSpot != None && VSize( Location - CurrentCoverSpot.Location ) > 128 )
			CurrentCoverSpot.bOccupied = false;

		//if( !bSawEnemy )
		//{
		bSawEnemy = true;
		//StopMoving();
		//PlayToWaiting( 0.12 );
		//GotoState( 'Hunting', 'Acquisition' );
		GotoState( 'HuntAcquisition' );
		// ChooseAttackState();
		//}
	}

	function bool SetEnemy( Actor NewEnemy )
	{
		local float rnd;

		if ( Global.SetEnemy( NewEnemy ) )
		{
			bDevious = false;
			BlockedPath = None;
			rnd = FRand();
			bReadyToAttack = true;
			// DesiredRotation = Rotator(Enemy.Location - Location);

			ChooseAttackState();
			return true;
		}

		return false;
	} 

	/*
	function Timer( optional int TimerNum )
	{
		if( TimerNum == 5 )
		{
			MoveTimer = -1.0;
			StopMoving();
			PlayToWaiting();
			GotoState( 'Attacking' );
		}
		else
		{
			bReadyToAttack = true;
			Enable('Bump');
			SetTimer(1.0, false);
		}
	}
	*/

	function HitWall( vector HitNormal, actor Wall )
	{
		if ( Physics == PHYS_Falling )
			return;

		if ( Wall.IsA( 'DoorMover' )  )
		{
			SpecialPause = 0.45;
			if ( SpecialPause > 0 )
			{
				StopMoving();
				NotifyMovementStateChange( MS_Waiting, MS_Walking );
			}

			SuspiciousActor = Wall;

			GotoState( 'Hunting', 'SpecialNavig' );

			return;
		}

		Focus = Destination;

		if ( PickWallAdjust() )
		{
			if ( Physics == PHYS_Falling )
				SetFall();
			else
				GotoState( 'Hunting', 'AdjustFromWall' );
		}
		else
			MoveTimer = -1.0;
	}

	function bool TryToward( inventory Inv, float Weight )
	{
		local bool success; 
		local vector pickdir, collSpec, minDest, HitLocation, HitNormal;
		local Actor HitActor;

		pickdir = Inv.Location - Location;
		if ( Physics == PHYS_Walking )
			pickDir.Z = 0;

		pickDir = Normal( PickDir );

		collSpec.X = CollisionRadius;
		collSpec.Y = CollisionRadius;
		collSpec.Z = FMax( 6, CollisionHeight - 18 );
		
		minDest = Location + FMin( 160.0, 3 * CollisionRadius ) * pickDir;
		HitActor = Trace( HitLocation, HitNormal, minDest, Location, false, collSpec );

		if ( HitActor == None )
		{
			success = ( Physics != PHYS_Walking );
			if ( !success )
			{
				collSpec.X = FMin( 14, 0.5 * CollisionRadius );
				collSpec.Y = collSpec.X;
				HitActor = Trace( HitLocation, HitNormal, minDest - ( /*18 +*/ MaxStepHeight ) * vect( 0, 0, 1 ), minDest, false, collSpec );
				success = ( HitActor != None );
			}

			if ( success )
			{
				MoveTarget = Inv;
				return true;
			}
		}

		return false;
	}

	function PickDestination()
	{
		local inventory Inv, BestInv, SecondInv;
		local float Bestweight, NewWeight, MaxDist, SecondWeight;
		local NavigationPoint path;
		local actor HitActor;
		local vector HitNormal, HitLocation, nextSpot, ViewSpot;
		local float posZ;
		local bool bCanSeeLastSeen;
		local int i;

		bAvoidLedges = false;

		if ( JumpZ > 0 )
			bCanJump = true;

		if ( ActorReachable( Enemy ) )
		{
			BlockedPath = None;

			if ( ( numHuntPaths < 8 + Skill ) || ( Level.TimeSeconds - LastSeenTime < 15 )
				|| ( ( Normal( Enemy.Location - Location ) Dot vector( Rotation ) ) > - 0.5 ) )
			{
				Destination = Enemy.Location;
				MoveTarget = None;
				numHuntPaths++;
			}
			else
				WhatToDoNext('','');

			return;
		}

		numHuntPaths++;

		ViewSpot = Location + BaseEyeHeight * vect( 0, 0, 1 );
		bCanSeeLastSeen = false;
		bCanSeeLastSeen = FastTrace( LastSeenPos, ViewSpot );

		if ( bCanSeeLastSeen )
			bHunting = !FastTrace( LastSeenPos, Enemy.Location );
		else
			bHunting = true;

		bHunting = true;

		if ( /*FRand() < 0.33 &&*/ BlockedPath == None )
		{
			// block the first path visible to the enemy
			if ( FindPathToward( Enemy ) != None )
			{
				for ( i=0; i<16; i++ )
				{
					if ( RouteCache[i] == None )
						break;
					if( Pawn( Enemy ).LineOfSightTo(RouteCache[i]) )
					{
						BlockedPath = RouteCache[i];
						break;
					}
				}
			}
			/*
			else if ( CanStakeOut() )
			{
				PlayToWaiting();
				GotoState('WaitingForEnemy');
				return;
			}
			*/
			else
			{
				if( bFixedPosition )
				{
					SightlessFireTime = 4.0;
					bSightlessFire = true;

					GotoState( 'WaitingForEnemy' );

					return;
				}

				if( bCanEmergencyJump )
				{
					bCanJump = true;
					JumpZ = 250;

					GotoState( 'Hunting' );

					bCanEmergencyJump = false;
				}
				else
				{
					bCanJump = false;
					JumpZ = -1;

					//GotoState( 'WaitingForEnemy' );

					RehuntCount++;

					GotoState( 'Hunting', 'ReHunt'  );
					
					// WhatToDoNext('', '');
				}

				return;
			}
		}

		// control path weights
		ClearPaths();

		BlockedPath.DrawScale = 2 * BlockedPath.Default.Cost;
		BlockedPath.Cost = 15000000;

		//BlockedPath.ExtraCost = 15000000;
		//RouteCache[ 0 ].Cost = 15000000;
		//RouteCache[ 0 ].ExtraCost = 15000000;

		if ( FindBestPathToward( Enemy, true ) )
			return;
		else
			MoveTarget = None;

		if ( bFromWall )
		{
			bFromWall = false;
			if ( !PickWallAdjust() )
			{
				//if ( CanStakeOut() )
				GotoState( 'WaitingForEnemy' );
				//else
				//	WhatToDoNext('', '');
			}

			return;
		}

		if ( LastSeeingPos != vect( 1000000, 0, 0 ) )
		{
			Destination = LastSeeingPos;
			LastSeeingPos = vect( 1000000, 0, 0 );

			if ( FastTrace( Enemy.Location, ViewSpot ) )
			{
				If (VSize( Location - Destination ) < 20)
				{
					SetEnemy( Pawn( Enemy ) );
					return;
				}

				return;
			}
		}

		bAvoidLedges = ( CollisionRadius > 42 );
		posZ = LastSeenPos.Z + CollisionHeight - Enemy.CollisionHeight;
		nextSpot = LastSeenPos - Normal( Enemy.Location - Enemy.OldLocation ) * CollisionRadius;
		nextSpot.Z = posZ;

		if ( FastTrace( nextSpot, ViewSpot ) )
			Destination = nextSpot;
		else if ( bCanSeeLastSeen )
			Destination = LastSeenPos;
		else
		{
			Destination = LastSeenPos;

			if ( !FastTrace( LastSeenPos, ViewSpot ) )
			{
				// check if could adjust and see it
				if ( PickWallAdjust() || FindViewSpot() )
				{
					if ( Physics == PHYS_Falling )
						SetFall();
					else
						GotoState( 'Hunting', 'AdjustFromWall' );
				}
				else if ( VSize( Enemy.Location - Location ) < 1200 )
				{
					GotoState( 'WaitingForEnemy' );
					return;
				}
				else
				{
					WhatToDoNext( 'Waiting', 'TurnFromWall' );
					return;
				}
			}
		}

		LastSeenPos = Enemy.Location;				
	}	

	function bool FindViewSpot()
	{
		local vector X,Y,Z;
		local bool bAlwaysTry;

		GetAxes( Rotation, X, Y, Z );

		// try left and right
		// if frustrated, always move if possible
		bAlwaysTry = bFrustrated;
		bFrustrated = false;
		
		if ( FastTrace( Enemy.Location, Location + 2 * Y * CollisionRadius ) )
		{
			Destination = Location + 2.5 * Y * CollisionRadius;
			return true;
		}

		if ( FastTrace( Enemy.Location, Location - 2 * Y * CollisionRadius ) )
		{
			Destination = Location - 2.5 * Y * CollisionRadius;
			return true;
		}

		if ( bAlwaysTry )
		{
			if ( FRand() < 0.5 )
				Destination = Location - 2.5 * Y * CollisionRadius;
			else
				Destination = Location - 2.5 * Y * CollisionRadius;

			return true;
		}

		return false;
	}

	function bool CrouchNodeNearby()
	{
		local NavigationPoint P;

		for( P = Level.NavigationPointList; P != None; P = P.NextNavigationPoint )
		{
			if( P.IsA( 'CrouchNode' ) )
			{
				CurrentCrouchNode = P;
				return true;
			}
		}

		return false;
	}

	function BeginState()
	{
		// FIXME: needed?
		if( Enemy != None && Pawn( Enemy ).Visibility <= 0 )
			GotoState( 'WaitingForEnemy' );

		HeadTrackingActor = Enemy;

		/*
		if( Pawn( Enemy ).GetPostureState() == PS_Crouching )
		{
			if( CrouchNodeNearby() )
			{	
				GotoState( 'CrouchAttack' );
				return;
			}
		}
		*/

		if( bFixedPosition )
			GotoState( 'WaitingForEnemy' );

		if( bCoverOnAcquisition )
		{
			//bCoverOnAcquisition = false;
			GotoState( 'NewCover' );
			return;
		}

		if( bAtDuckPoint || bAtCoverPoint )
		{
			if( !MyCoverPoint.bExitOnCantSee )
			{
			 // // log( self$" Going to WaitingForEnemy state 10" );
				GotoState( 'WaitingForEnemy' );
				return;
			}
		}

		SetTimer( 0.25, true, 5 );
		SpecialGoal = None;
		SpecialPause = 0.0;
		bFromWall = false;
		SetAlertness(0.5);
	}

	function EndState()
	{
		/*
		if( MyCombatController != None )
			MyCombatController.UnsetHunting( self );
		*/

		if( Enemy != None )
			HeadTrackingActor = Enemy;

		bSawEnemy = false;
		bAvoidLedges = false;
		bHunting = false;

		if ( JumpZ > 0 )
			bCanJump = true;

		bCanSayPinDownPhrase = true;
	}

CrouchWalk:

	PlayToCrouch();
	FinishAnim( 2 );
	PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	Sleep( 50.0 );

ReHunt:

	Sleep( 0.25 );

	if( RehuntCount < 20 )
		GotoState( 'Hunting' );
	else
		GotoState( 'WaitingForEnemy' );

AdjustFromWall:
	Enable( 'AnimEnd' );
	StrafeTo( Destination, Focus );

	Destination = Focus; 

	if ( MoveTarget != None )
		Goto( 'SpecialNavig' );
	else
		Goto( 'Follow' );

Acquisition:

	// Optional sleep time, else hunt will stop at the moment enemy is sighted. What's best?
	Sleep( 0.1 );

	StopMoving();
	PlayToWaiting( 0.12 );
	PlayWeaponIdle( 0.12 );
	Sleep( 0.13 );
	ChooseAttackState();

Begin:

	//bAtCoverPoint = false;
	//bAtDuckPoint = false;

	// Handle standing back up if necessary, else continue fire loop.
	if( GetPostureState() == PS_Crouching )
	{
		PlayWeaponIdle( 0.12 );

		bIntoCrouch = true;

		PlayToStanding();
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );

		bIntoCrouch = false;

		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
		Sleep( 0.15 );
	}

	if( !bSteelSkin && SpeechCoordinator != None )
		SpeechCoordinator.RequestSound( self, 'Hunting' );
	
	if( getSequence( 1 ) == 'T_WeaponChange2' )
		FinishAnim( 1 );

	bFire = 0;
	numHuntPaths = 0;

AfterFall:

	NotifyMovementStateChange( MS_Running, MS_Waiting );
	bFromWall = false;

Follow:

	WaitForLanding();

	if( Enemy.Physics != PHYS_Falling )
		PickDestination();
	else
	{
		Sleep( 0.2 );
		Goto( 'Follow' );
	}

SpecialNavig:

	if( bAtCoverPoint || bAtDuckPoint )
	{
		bAtCoverPoint = false;
		bAtDuckPoint = false;

		MyCoverPoint.Taken = false;
	}

	if ( SpecialPause > 0.0 )
	{
		if( !DoorMover( SuspiciousActor ).bLocked && DoorMover( SuspiciousActor ).bKickable )
		{
			Acceleration = vect( 0, 0,0 );

			NotifyMovementStateChange( MS_Waiting, MS_Walking );

			if( NeedToTurn( SuspiciousActor.Location ) )
			{
				StopMoving();
	
				if( ( Normal( vector( Rotation ) cross vect( 0, 0, 1 ) ) dot( Location - Enemy.Location ) ) > 0 )
					PlayTurnRight();
				else
					PlayTurnLeft();

				TurnTo( SuspiciousActor.Location );
				PlayToWaiting();
			}

			PlayAllAnim( 'A_Kick_Front',, 0.2, false );

			DoorMover( SuspiciousActor ).bKickedOpen = true;
			DoorMover( SuspiciousActor ).Used( self, self );			
			FinishAnim( 0 );

			SpecialPause = 0;
			bFire = 0;
			bAltFire = 0;
		}
		else
		{
			Focus = Destination;

			if ( PickWallAdjust() )
				GotoState( 'Roaming', 'AdjustFromWall' );
			else
				MoveTimer = -1.0;
		}

		Sleep( SpecialPause );

		SpecialPause = 0.0;

		Enable( 'AnimEnd' );
		Goto( 'AfterFall' );
	}

	NotifyMovementStateChange( MS_Running, MS_Waiting );

	if ( MoveTarget == None )
	{
		PlayTopAnim( 'None' );
		PlayToRunning();
		MoveTo( Destination, GetRunSpeed() );
	}
	else
	{
		PlayTopAnim( 'None' );
		PlayToRunning();

		if( bSteelSkin )
			Destination = MoveTarget.Location;

		MoveToward( MoveTarget, GetRunSpeed() );
	}

	Goto( 'Follow' );
}

/*-----------------------------------------------------------------------------
	HuntAcquisition State. 
-----------------------------------------------------------------------------*/
state HuntAcquisition
{

Begin:
	Sleep( 0.12 );
	StopMoving();
	PlayToWaiting( 0.12 );
	ChooseAttackState();
}

/*-----------------------------------------------------------------------------
	Approach State. 
-----------------------------------------------------------------------------*/
state Approach
{
	function Tick( float DeltaTime )
	{
		local rotator Yaw1, Yaw2;

		if( bIsTurning )
		{
			Destination = HeadTrackingActor.Location;

			if( VSize( vector( AYaw1 ) - vector( AYaw2 ) ) > 0.4 )
			{
				if( ( rotator( Destination - Location ) - Rotation).Yaw < 0)
				{
					if( GetSequence( 2 ) != 'B_StepLeft' )
						PlayBottomAnim( 'B_StepLeft', 1.25, 0.2, true );
				}
				else
				{
					if( GetSequence( 2 ) != 'B_StepRight' )
						PlayBottomAnim( 'B_StepRight', 1.25, 0.2, true );
				}
			}
			else if( GetSequence( 2 ) == 'B_StepLeft' || GetSequence( 2 ) == 'B_StepRight' )
				GotoState( GetStateName(), 'DoneTurn' );
		}

		Super.Tick( DeltaTime );
	}

	function AnimEndEx( int Channel )
	{
		if( Channel == 1 ) 
			PlayWeaponIdle();
	}

	function BeginState()
	{
		Enable( 'EnemyNotvisible' );
		HeadTrackingActor = Enemy;
	}

	function vector GetApproachPoint()
	{
		local vector X, Y, Z, CheckPoint, HitNormal, HitLocation;
		local actor HitActor;

		//GetAxes( Rotation, X, Y, Z );
		GetAxes( rotator( Enemy.Location - Location ), X, Y, Z );

		CheckPoint = ( Location + ( 24 * X ) );
		
		HitActor = Trace( HitLocation, HitNormal, Location + ( -64 * X ), Location, true );
		if( HitActor != None )
		{
			ChooseAttackState();
			return vect( 0, 0, 0 );
		}

		if( PointReachable( CheckPoint ) && CanSeeEnemyFrom( CheckPoint ) )
			return CheckPoint;
	}

DoneTurn:
	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );

	bIsTurning = false;

Begin:

	Enable( 'AnimEnd' );

	if( GetPostureState() == PS_Crouching )
	{
		bIntoCrouch = true;

		PlayToStanding();
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );

		bIntoCrouch = false;

		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
		PlayWeaponIdle();
		Sleep( 0.15 );
	}

	if( !IsAnimating( 0 ) )
		PlayToWaiting( 0.12 );

	Enable( 'AnimEnd' );

	RotationRate.Yaw = 80000;

	//DesiredRotation = rotator( HeadTrackingActor.Location - Location );
	dnWeapon( Weapon ).FireAnim.AnimSeq = '';

Turning:

	if( !IsAnimating( 1 ) )
	{
		StopFiring();	
		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );
	}

	if( MustTurn( Enemy ) )
	{
		Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

BeginRetreat:

PostBegin:

	//dnWeapon( Weapon ).FireAnim.AnimTween = 0.24;
	//PlayTopAnim( 'T_M16Fire',, 0.1, false, false, true );
	//PlayRangedAttack();
	//PlayOwnedSound(sound'dnsWeapn.m16.GunFire053', SLOT_Interface, SoundDampening*0.4 );
	//Weapon.ClientSideEffects( false );
	//Sleep( 0.1 + ( FRand() * 0.1 ) );
	//bRotateToEnemy = true;

	Destination = GetApproachPoint();

	if( GetSequence( 2 ) != 'B_SneakWalkBack' ) 
	{
		PlayBottomAnim( 'B_Walk',, 0.12, true );
		PlayWeaponIdle();
	}

	StrafeTo( Destination, Enemy.Location, 0.14 );
	
	//bRotateToEnemy = false;

	if( VSize( Location - Enemy.Location ) > 300 )
	{
		FireController.Destroy();
		ChooseAttackState();
	}
	else
		Goto( 'PostBegin' );
}

/*-----------------------------------------------------------------------------
	Retreat State. 
-----------------------------------------------------------------------------*/
state Retreat 
{
	ignores SeePlayer;

	function HitWall( vector HitNormal, Actor HitWall )
	{
		StopMoving();
		PlayToWaiting( 0.12 );
		ChooseAttackState();
	}
	function CheckReload()
	{
		HiddenReload();
	}

	function Bump( actor Other )
	{
		StopMoving();
		PlayToWaiting( 0.12 );
		ChooseAttackState();
	}

	// SetcallBackTimer( time, true/false, function name )
	// EndCallBackTimer()

	function AutoFireWeapon()
	{
		// FIXME: Auto reload weapon (temporary).
		if( Weapon.GottaReload() )
		{
			GotoState( 'Retreat', 'Reload' );
			EndCallBackTimer( 'AUtoFireWeapon' );
		}

		bFire = 1;

		dnWeapon( Weapon ).FireAnim.AnimTween = 0.1;
		PlayWeaponFire();

		Weapon.Fire();
	}

	function AnimEndEx( int Channel )
	{
		if( Channel == 1 && GetSequence( 0 ) != 'A_RollRightA' )
			PlayWeaponIdle();
	}

	function EndState()
	{
		EndCallBackTimer( 'EnemyDistanceCheck' );
		EndCallBackTimer( 'CheckReload' );
		SetAutoFireOff();

		MinHitWall = Default.MinHitWall;
	}

	function SetPlayerEnemy()
	{
		local PlayerPawn P;

		foreach allactors( class'PlayerPawn', P )
		{
			Enemy = P;
			break;
		}
	}

	function Tick( float DeltaTime )
	{
		local rotator Yaw1, Yaw2;

		if( GetSequence( 0 ) == 'A_SneakWalkBack' && MustTurn( Enemy ) )
		{
			StopMoving();
			PlayToWaiting();

			if( VSize( Location - Enemy.Location ) < 300 )
				GotoState( 'Retreat', 'Begin' );
			else
				ChooseAttackState();
		}
		/*
		else if( bIsTurning )
		{
			if( HeadTrackingActor == None )
				HeadTrackingActor = Enemy;

			Destination = HeadTrackingActor.Location;
			
			if( VSize( vector( AYaw1 ) - vector( AYaw2 ) ) > 0.4 )
			{
				if( ( rotator( Destination - Location ) - Rotation).Yaw < 0)
				{
					if( GetSequence( 2 ) != 'B_StepLeft' )
						PlayBottomAnim( 'B_StepLeft', 1.25, 0.2, true );
				}
				else
				{
					if( GetSequence( 2 ) != 'B_StepRight' )
						PlayBottomAnim( 'B_StepRight', 1.25, 0.2, true );
				}
			}
			else if( GetSequence( 2 ) == 'B_StepLeft' || GetSequence( 2 ) == 'B_StepRight' )
				GotoState( GetStateName(), 'DoneTurn' );
		}*/

		Super.Tick( DeltaTime );
	}

	/*
	function AnimEndEx( int Channel )
	{
		if( Channel == 1 ) 
			PlayWeaponIdle();
	}
	*/

	function EnemyDistanceCheck()
	{
		if( VSize( Enemy.Location - Location ) < 135 )
		{
			bRetreatAtStartup = false;

			EndCallBackTimer( 'EnemyDistanceCheck' );
			SetAutoFireOff();

			GotoState( 'Idling' );
		}
	}
			
	function BeginState()
	{
		Enable( 'EnemyNotvisible' );

		HeadTrackingActor = Enemy;
		MinHitWall = 400;

		if( bRetreatAtStartup )
			SetCallBackTimer( 0.15, true, 'EnemyDistanceCheck' );

		SetCallBackTimer( 1.0, true, 'CheckReload' );

		/*
		SetcallBackTimer( time, true/false, function name )
		EndCallBackTimer()

		if( RetreatTimer > 0.0 )
			SetCallBackTimer( RetreatTimer, false, 'BreakRetreat' );
		*/
	}
	

	function BreakRetreat()
	{
		GotoState( 'Patrolling' );
		EndCallBackTimer( 'BreakRetreat' );
	}

	function vector GetRetreatPoint()
	{
		local vector X, Y, Z, CheckPoint, HitNormal, HitLocation;
		local actor HitActor;
		local vector Loc1, Loc2, Loc3, Loc4;
		local AICoverController Temp;
		local vector VectorList[ 3 ];
		local int C;

		GetAxes( rotator( normal( Enemy.Location - Location ) ), X,Y,Z );

		VectorList[ 0 ] = Location + ( ( CollisionRadius ) * Y );
		VectorList[ 1 ] = Location - ( ( CollisionRadius ) * Y );
		VectorList[ 2 ] = Location + ( ( CollisionHeight ) * Z );
		VectorList[ 3 ] = Location - ( ( CollisionHeight ) * Z );

		for( C = 0; C <= 3; C++ )
		{
			HitActor = Trace( HitLocation, HitNormal, VectorList[ C ] + ( -72 * X ), VectorList[ C ], true );
			if( HitActor != None )
			{
				StopMoving();
				PlayToWaiting( 0.12 );
				ChooseAttackState();
				return vect( 0, 0, 0 );
			}
		}
	
		//GetAxes( rotator( normal(  Enemy.Location - Location ) ), X, Y, Z );

		CheckPoint = ( Location + ( -24 * X ) );
		
		/*
		HitActor = Trace( HitLocation, HitNormal, Location + ( -64 * X ), Location, true );
		if( HitActor != None )
		{
			MoveTimer = -1.0;
			PlayToWaiting( 0.12 );
			ChooseAttackState();
			return vect( 0, 0, 0 );
		}
		*/

		if( PointReachable( CheckPoint ) && CanSeeEnemyFrom( CheckPoint ) )
			return CheckPoint;
	}

	function bool SetRetreatPoint()
	{
		local vector X, Y, Z, CheckPoint, HitNormal, HitLocation;
		local actor HitActor;
		local vector Loc1, Loc2, Loc3, Loc4;
		local AICoverController Temp;
		local vector VectorList[ 4 ];
		local int C;
		local AICoverController Testing;

		GetAxes( Rotation, X,Y,Z );

		VectorList[ 0 ] = Location + ( ( CollisionRadius ) * Y );
		VectorList[ 1 ] = Location - ( ( CollisionRadius ) * Y );
		VectorList[ 2 ] = Location + ( ( CollisionHeight ) * Z );
		VectorList[ 3 ] = Location - ( ( CollisionHeight ) * Z );

		for( C = 0; C <= 3; C++ )
		{
			HitActor = Trace( HitLocation, HitNormal, VectorList[ C ] + ( -72 * X ), VectorList[ C ], true );
			if( HitActor != None )
			{
				StopMoving();
				PlayToWaiting( 0.12 );
				//ChooseAttackState();
				return false;
			}
		}
	
		// GetAxes( rotator( normal(  Enemy.Location - Location ) ), X, Y, Z );

		CheckPoint = ( Location + ( -24 * X ) );

		/*
		HitActor = Trace( HitLocation, HitNormal, Location + ( -64 * X ), Location, true );	
		if( HitActor != None )
		{
			MoveTimer = -1.0;
			PlayToWaiting( 0.12 );
			ChooseAttackState();
			return vect( 0, 0, 0 );
		}
		*/

		if( PointReachable( CheckPoint ) && CanSeeEnemyFrom( CheckPoint ) )
		{
			RetreatLocation = CheckPoint;
			return true;
		}
	}
Reload:

	if( RegularWeapon() )
	{
		Disable( 'AnimEnd' );
		StopFiring();
		PlayTopAnim(dnWeapon( Weapon ).ReloadStartAnim.AnimSeq,, 0.1 );
		dnWeapon( Weapon ).AmmoType.AddAmmo( 9999, 0 );
		FinishAnim( 1 );

		if( Pistol( Weapon ) != None )
			Weapon.AmmoLoaded = 8;
		else
			Weapon.AmmoLoaded = 50;

		bReloading = false;

		Goto( 'Begin' );
	}

DoneTurn:

	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );

	bIsTurning = false;

Begin:

	Enable( 'AnimEnd' );

	if( GetPostureState() == PS_Crouching )
	{
		bIntoCrouch = true;

		PlayToStanding();
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );

		bIntoCrouch = false;

		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
		PlayWeaponIdle();
		Sleep( 0.15 );
	}

	if( !IsAnimating( 0 ) )
		PlayToWaiting( 0.12 );

	Enable( 'AnimEnd' );

	RotationRate.Yaw = 80000;
	DesiredRotation = rotator( Enemy.Location - Location );

	dnWeapon( Weapon ).FireAnim.AnimSeq = '';

Turning:

	if( !IsAnimating( 1 ) )
	{
		StopFiring();	
		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );
	}

	if( MustTurn( Enemy ) )
	{
		Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

BeginRetreat:

	//FireController = Spawn( class'AIFireController', self );
	//FireController.Target = self;

	if( bFire == 0 )
		SetAutoFireOn();

PostBegin:

	//dnWeapon( Weapon ).FireAnim.AnimTween = 0.24;
	//PlayTopAnim( 'T_M16Fire',, 0.1, false, false, true );
	//PlayRangedAttack();
	//PlayOwnedSound(sound'dnsWeapn.m16.GunFire053', SLOT_Interface, SoundDampening*0.4 );
	//Weapon.ClientSideEffects( false );
	//Sleep( 0.1 + ( FRand() * 0.1 ) );
	//bRotateToEnemy = true;

	if( bRetreatAtStartup )
		Goto( 'RetreatToPoint' );

	//estination = GetRetreatPoint();
	if( !SetRetreatPoint() ) //if( Destination == vect( 0, 0, 0 ) || ( VSize( Destination - Enemy.Location ) < VSize( Location - Enemy.Location ) ) )
	{
		FinishAnim( 2 );
		PlayToWaiting( 0.12 );
		StopMoving();
		ChooseAttackState();
	}
	else
	{
		//Sleep( 1.0 );
		//TurnTo( Enemy.Location );
		//Goto( 'PostBegin' );

		if( GetSequence( 2 ) != 'A_SneakWalkBack' ) 
			PlayAllAnim( 'A_SneakWalkBack',, 0.12, true );

		// StrafeTo( RetreatLocation, Enemy.Location, 0.16 );
		RotationRate.Yaw = 0;
		MoveTo( RetreatLocation, 0.16 );
		
		RotationRate.Yaw = Default.RotationRate.Yaw;

		TurnTo( Enemy.Location );

		if( VSize( Location - Enemy.Location ) > 300 )
		{
			if( GetSequence( 0 ) == 'A_SneakWalkBack' ) 
			{
				FinishAnim( 0 );
				PlayToWaiting( 0.12 );
			}

			FireController.Destroy();

			ChooseAttackState();
		}
		else
			Goto( 'PostBegin' );
	}

RetreatToPoint:

	//SetPlayerEnemy();
	RetreatDestination = FindActorTagged( class'Actor',RetreatTag );
	
	if( !FindBestPathToward( RetreatDestination, true ) )
	{
		GotoState( 'Idling' );
	}
	else
	{
		if( GetSequence( 2 ) != 'A_SneakWalkBack' ) 
			PlayAllAnim( 'A_SneakWalkBack',, 0.12, true );

		bRotateToEnemy = true;

		//StrafeTo( Destination, Enemy.Location, 0.16 );
		MoveToward( MoveTarget, 0.16 );

		//bRotateToEnemy = false;

		if( VSize( Location - RetreatDestination.Location ) > 48 )
			Goto( 'RetreatToPoint' );
		else
		{
			bRetreatAtStartup = false;
			GotoState( 'Idling' );
		}
	}
}

/*-----------------------------------------------------------------------------
	CrouchAttack State. 
-----------------------------------------------------------------------------*/
/*
state CrouchAttack
{
	function SeePlayer( actor Seen )
	{
		GotoState( 'CrouchAttack', 'Firing' );
	}

	function BeginState()
	{
		SetCollisionSize( CollisionRadius, 16 );	
		SetPhysics( PHYS_Falling );
		bHunting = true;
	}

	function EndState()
	{
		PlayAllAnim( 'A_CrchIdle',, 0.1, true );
	}

	function PickDest()
	{
		local ProtonMonitorPoint PMP;

		local int i;
		local bool bSuccess;

		if( CurrentPoint != None )
		{
			for( i = 0; i <= 15; i++ )
			{
				if( CurrentPoint.AccessiblePoints[ i ] != None && CurrentPoint.AccessiblePoints[ i ] != CurrentPoint )
				{
					if( CanSeeEnemyFrom( CurrentPoint.AccessiblePoints[ i ].Location ) && LineOfSightTo( CurrentPoint.AccessiblePoints[ i ] ) )
					{
						CurrentPoint = ProtonMonitorPoint( CurrentPoint.AccessiblePoints[ i ] );
						Destination = CurrentPoint.Location;
						return;
					}
				}
			}
			CurrentPoint = ProtonMonitorPoint( CurrentPoint.GetRandomReachablePoint() );
			Destination = CurrentPoint.Location;
		}
		else
		{
		foreach allactors( class'ProtonMonitorPoint', PMP )
		{
			if( Destination != PMP.Location && PMP != CurrentPoint && CanSeeEnemyFrom( PMP.Location ) )
			{
				CurrentPoint = PMP;
				Destination = PMP.Location;
				break;
			}
		}
		}
	}

	function bool CanSeeEnemyFrom( vector aLocation, optional float NewEyeHeight, optional bool bUseNewEyeHeight )
	{
		local actor HitActor;
		local vector HitNormal, HitLocation, HeightAdjust;

		if( bUseNewEyeHeight )
		{
			HeightAdjust.Z = NewEyeHeight;
		}
		else
			HeightAdjust.Z = BaseEyeHeight;
		HitActor = Trace( HitLocation, HitNormal, Enemy.Location, aLocation + HeightAdjust, true );
		if( HitActor == Enemy )
		{
			return true;
		}
		return false;
	}

	function EnemyNotVisible()
	{
		GotoState( 'CrouchAttack', 'Begin' );
	}
Firing:
	Enable( 'EnemyNotVisible' );
	// log( self$" ==== PLAYING KNEEL IDLE 7" );
	PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	// // // log( self$"Disable SeePlayer 17 for "$self );
	Disable( 'SeePlayer' );
	Enable( 'EnemyNotVisible' );
	TurnTo( Enemy.Location );
	if( Weapon.GottaReload() )
	{
		NextState = GetStateName();
		NextLabel = 'AfterFire';
		GotoState( 'Reloading' );
	}
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.24;
	PlayRangedAttack();
	PlayOwnedSound(sound'dnsWeapn.m16.GunFire053', SLOT_Interface, SoundDampening*0.4 );
	Weapon.ClientSideEffects( false );
	PlayTopAnim( 'T_M16Fire', 6.0, 0.1, false, false, true );
	Sleep( 0.35 + ( FRand() * 0.1 ) );
	Goto( 'Firing' );

Begin:
	Disable( 'EnemyNotVisible' );
	PlayToCrouch();
	SetPostureState( PS_Crouching );
	FinishAnim( 2 );
	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_CrchWalk',, 0.12, true );
	MoveTo( CurrentCrouchNode.Location, 0.12 );
Moving:
	PlayAllAnim( 'A_CrchWalk',, 0.12, true );
	PickDest();
	if( Destination != vect( 0, 0, 0 ) )
	{
		MoveTo( Destination, 0.12  );
	}
	StopMoving();
	// log( self$" ==== PLAYING KNEEL IDLE 8" );
	PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	Sleep( 0.5 );
	Goto( 'MOving' );
}
*/
/*
Begin:
	if( CurrentCrouchNode != None )
	{
	//	PlayToRunning();
	//	MoveTo( CurrentCrouchNode.Location );
		StopMoving();
		//// //// // // // // log( CurrentCrouchNode: "$CurrentCrouchNode );
	
		PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	}
Moving:
	//ChangeCollisionHeightToCrouching();
	SetCollisionSize( 4, 4 );
	SetPhysics( PHYS_FAlling );
	WaitForLanding();
	PlayToCrouch();
	FinishAnim( 2 );
	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_CrchWalk',, 0.12, true );
	if( !FindBestPathToward( Enemy, true ) )
	{
		//// //// // // // // log( CANNOT FIND PATH :"$CollisionHeight );
		Sleep( 0.25 );
	}	
	else
	{
		//// //// // // // // log( FOUND PATH TO "$Enemy );
		//// //// // // // // log( FIND PATH SUCCESSFUL" );
		MoveTo( Destination, 0.12 );
	}
	Goto( 'Moving' );
}
*/

/*-----------------------------------------------------------------------------
	DodgeSideStep State. 
-----------------------------------------------------------------------------*/
state DodgeSideStep
{
	ignores EnemyNotVisible, SeePlayer;

	function HitWall( vector HitNormal, actor Wall )
	{
		StopMoving();
		PlayToWaiting( 0.12 );
		ChooseAttackState();
	}

	function BeginState()
	{
		MinHitWall = 400;

		if( Enemy == None && ( bStrafeLeftOnSpawn || bStrafeRightOnSpawn ) )
			ForceEnemy();
	}

	function ForceEnemy()
	{
		local PlayerPawn P;

		foreach allactors( class'PlayerPawn', P )
		{
			Enemy = P;
			HeadTrackingActor = P;
		}
	}

	function bool SetDodgeFireDestination()
	{
		local vector X, Y, Z, HitLocation, HitNormal;
		local bool bLeft;
		local Actor HitActor;

		GetAxes( Rotation, X, Y, Z );
		DodgeLeft = 0;
		DodgeRight = 0;

		if( bStrafeLeftOnSpawn )
		{
			Y *= -1;
			Destination = Location + Y * 75;
			Dodgeleft = 1;
			return true;
		}
		else if( bStrafeRightOnSpawn )
		{
			Destination = Location + Y * 75;
			DodgeRight = 1;
			return true;
		}

		// Pick a direction to try to dodge.
		if( FRand() < 0.5 )
		{
			bLeft = true;
			Y *= -1;
		}

		// Check for obstructions, if there are any then try the opposite direction.
		HitActor = Trace( HitLocation, HitNormal, Location + Y * ( 136 ), Location, true );

		if( HitActor != None )
		{
			Y *= -1;
			bLeft = !bLeft;
			HitActor = Trace( HitLocation, HitNormal, Location + Y * ( 136 ), Location, true );
			if( HitActor != None )
				return false;
		}
	
		Destination = Location + Y * ( 75 );

		if( !PointReachable( Destination ) )
			return false;
		
		if( bLeft )
		{
			// PlayBottomAnim( 'B_DodgeLeftA', 1.35, 0.2, false );
			// PlayWeaponIdle();
			DodgeLeft = 1;
		}
		else
		{
			// PlayBottomAnim( 'B_DodgeRightA', 1.5, 0.2, false );
			// PlayWeaponIdle();
			DodgeRight = 1;
		}

		return true;
	}
	
	function EndState()
	{
		MinHitWall = 400;

		SetAutoFireOff();

		if( CurrentCoverSpot != None )
		{
			if( VSize( CurrentCoverSpot.Location - Location ) > 128 )
			{
				CurrentCoverSpot.bOccupied = false;
				CurrentCoverSpot.OccupiedBy = none;
				CurrentCoverSpot = None;
			}
		}
	}

Begin:

	Enable( 'AnimEnd' );
	
	if( GetSequence( 2 ) == 'B_KneelIdle' || GetPostureState() == PS_Crouching )
	{
		bIntoCrouch = true;
		PlayToStanding();
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );
		bIntoCrouch = false;
		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
		Sleep( 0.15 );
		TurnToward( Enemy );
	}

	DesiredRotation.Yaw = Rotation.Yaw;
	RotationRate.Yaw = 0;
	
	if( SetDodgeFireDestination() )
	{
		//HeadTrackingActor = None;
		bCanTorsoTrack = true;
		PlayWeaponIdle();

		if( DodgeRight == 1 )
			PlayBottomAnim( 'B_DodgeRightA', 1.35, 0.2, false );
		else
			PlayBottomAnim( 'B_DodgeLeftA', 1.5, 0.2, false );
		Sleep( 0.1 );

		//FireController = Spawn( class'AIFireController', self );
		//FireController.Target = self;

		if( bFire == 0 && !bShieldUser )
			SetAutoFireOn();

		StrafeTo( Destination, ( Location + vector( Rotation ) * 32 ), 0.5 );
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );

		//FireController.Destroy();
		StopMoving();
		PlayToWaiting( 0.14 );
		SetAutoFireOff();
		PlayWeaponIdle();

		HeadTrackingActor = Enemy;
		bRotateToDesired = true;

		Sleep( 0.25 );
	}

	RotationRate.Yaw = Default.RotationRate.Yaw;

	ChooseAttackState( 'AfterFire' );
}

/*-----------------------------------------------------------------------------
	DodgeRoll State. 
-----------------------------------------------------------------------------*/
state DodgeRoll
{
	ignores EnemyNotVisible, SeePlayer;

	function ForceRollDodgeDestination()
	{
		local vector X, Y, Z, HitLocation, HitNormal;
		local bool bLeft;
		local Actor HitActor;

		GetAxes( Rotation, X, Y, Z );

		if( bRollLeftOnSpawn )
			Y *= -1;
		Destination = Location + Y * ( 190 );
	}

	function bool SetRollDodgeDestination()
	{
		local vector X, Y, Z, HitLocation, HitNormal;
		local bool bLeft;
		local Actor HitActor;

		GetAxes( Rotation, X, Y, Z );
	
		DodgeLeft = 0;
		DodgeRight = 0;

		if( bRollLeftOnSpawn )
		{
			Y *= -1;
			Destination = Location + Y * 190;
			DodgeLeft = 1;
			return true;
		}
		else if( bRollRightOnSpawn )
		{
			Destination = Location + Y * 190;
			DodgeRight = 1;
			return true;
		}

		// Pick a direction to try to dodge.
		if( FRand() < 0.5 )
		{
			bLeft = true;
			Y *= -1;
		}

		// Check for obstructions, if there are any then try the opposite direction.
		HitActor = Trace( HitLocation, HitNormal, Location + Y * ( 200 ), Location, true );

		if( HitActor != None )
		{
			Y *= -1;
			bLeft = !bLeft;
			HitActor = Trace( HitLocation, HitNormal, Location + Y * ( 200 ), Location, true );

			if( HitActor != None )
			{
				MoveTimer = -1.0;
				return false;
			}
		}
	
		Destination = Location + Y * ( 190 );

		if( !CanSeeEnemyFrom( Location + Y * 190 ) )
		{
			MoveTimer = -1.0;
			return false;
		}

		if( !PointReachable( Destination ) || !CanSeeEnemyFrom( Destination ) )
			return false;

		PlayTopAnim( 'None' );
	
		if( bLeft )
			DodgeLeft = 1;
		else
			DodgeRight = 1;
		return true;
	}	

	function BeginState()
	{
		if( Enemy == None && ( bRollLeftOnSpawn || bRollRightOnSpawn ) )
			ForceEnemy();
	}

	function ForceEnemy()
	{
		local PlayerPawn P;

		foreach allactors( class'PlayerPawn', P )
		{
			Enemy = P;
			HeadTrackingActor = P;
		}
	}

Begin:

	StopFiring();

	if( GetSequence( 2 ) == 'B_KneelIdle' || GetPostureState() == PS_Crouching )
	{
		bIntoCrouch = true;
		PlayToStanding();
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );
		bIntoCrouch = false;
		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
		Sleep( 0.15 );
		TurnToward( Enemy );
	}

	if( SetRollDodgeDestination() )
	{
		RotationRate.Yaw = 0;
		bRollLeftOnSpawn = false;
		bRollRightOnSpawn = false;

		PlayTopAnim( 'None' );

		if( DodgeRight == 1 )
			PlayAllAnim( 'A_RollRightA',, 0.17, false );
		else
			PlayAllAnim( 'A_RollLeftA',, 0.17, false );

		bRolling = true;
		HeadTrackingActor = None;

		Disable( 'AnimEnd' );

		bRotateToDesired = false;

		StopFiring();
		Sleep( 0.14 );
		StrafeTo( Destination, Enemy.Location, 1.0 );
		FinishAnim( 0 );
		PlayWeaponIdle();	

		bCrouchShiftingDisabled = true;

		SetCrouchDisabled();
		SetPostureState( PS_Crouching );
		PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
		StopMoving();
		Enable( 'AnimEnd' );

		HeadTrackingActor = Enemy;
		bRotateToDesired = true;

		Sleep( 0.25 );

		bRolling = false;
		RotationRate.Yaw = Default.RotationRate.Yaw;
	}

	ChooseAttackState( 'AfterFire' );
}

/*-----------------------------------------------------------------------------
	Tentacle attack state: Primary melee attack state for snatched humans...
-----------------------------------------------------------------------------*/
state TentacleThrust
{
	ignores SeePlayer;

	function TentAbort()
	{
		local float Dist;

		if( VSize( Location - Enemy.Location ) > 112 )
		{
			PlayToWaiting( 0.12 );

			MyMOuthTentacle.Destroy();
			MyMouthTentacle = None;
	
			GotoState( 'TentacleThrust', 'Ending' );
		}
	}

	function bool EvalLipSync()
	{
		return false;
	}

	function bool EvalBlink()
	{
		return false;
	}

	
	function TakeDamage(int Damage, Pawn InstigatedBy, vector HitLocation,
						vector Momentum, class<DamageType> DamageType)
	{
		local EPawnBodyPart BodyPart;
		local bool bWasHealthy;
		
		Super.TakeDamage(Damage, InstigatedBy, HitLocation, Momentum, DamageType);

		BodyPart = GetPartForBone( DamageBone );

		if( IsInState( 'TentacleThrust' ) )
			PlayDamage( BodyPart, bShortPains, true, Damage );
		else
			PlayDamage(BodyPart, bShortPains,, Damage );

		if( !bSnatched && !bAggressiveToPlayer )
			GotoState( 'Cowering' );

	}
	

	function BeginState()
	{
		local MeshInstance Minst;
		local int Bone;
		local Vector V, X;

		local Pawn P;

		OldEnemy = Enemy;
		SetEnemy( None );
		bFire = 0;
	}

Begin:
	StopMoving();
	StopFiring();

	if( GetPostureState() == PS_Crouching )
		HandleCrouching();

	if( MyMouthTentacle != None )
		MyMouthTentacle.Destroy();

	if( GetSequence( 0 ) != 'A_KnockDownF_All' )
	{
		if( MyMouthTentacle == None )
		{
			if( FRand() < 0.4 )
			{	
				TentacleAttackType = TENTACLE_Thrust;
				MyMouthTentacle = CreateTentacle( TentacleOffsets.MouthOffset, TentacleOffsets.MouthRotation, 'Lip_U' );
			}
			else
			{
				TentacleAttackType = TENTACLE_Slash;
				MyMouthTentacle = CreateTentacle( TentacleOffsets.MouthOffset, TentacleOffsets.MouthRotation, 'Lip_U' );
			}
		}

		if( MyShoulderTentacle1 == None && FRand() < 0.25 )
		{
			MyShoulderTentacle1 = CreateTentacle( TentacleOffsets.RightShoulderOffset, TentacleOffsets.RightShoulderRotation, 'Chest' );
			MyShoulderTentacle1.GotoState( 'ShoulderTentacle' );
		}

		if( MyShoulderTentacle2 == None && FRand() < 0.25 )
		{
			MyShoulderTentacle2 = CreateTentacle( TentacleOffsets.LeftShoulderOffset, TentacleOffsets.LeftShoulderRotation, 'Chest' );
			MyShoulderTentacle2.GotoState( 'ShoulderTentacle' );
		}

		HeadTrackingActor = OldEnemy;
		HeadTracking.DesiredWeight = 34.0;
		HeadTracking.WeightRate = 24.0;

		TurnTo( OldEnemy.Location );
		PlayToWaiting();

		bFire = 0;
		bAltFire = 0;

		Sleep( 0.1 );
		PlayTopAnim( 'None' );
		PlayBottomAnim( 'none' );

		DesiredRotation = rotator( OldEnemy.Location - Location );
		DesiredRotation.Pitch = 0;

		if( Physics != PHYS_Swimming )
		{
			if( TentacleAttackType == TENTACLE_Thrust ) 
				PlayAllAnim( 'A_Tentacle_Attck3', 1.0, 0.1, false );
			else if( TentacleAttackType == TENTACLE_Slash )
				PlayAllAnim( 'A_TentAttackMSwipeA', 1.0, 0.1, false );
		}

		MyMouthTentacle.bHidden = false;

		if( GetSequence( 0 ) == 'A_Tentacle_Attck3' )
		{
			MyMouthTentacle.bNewAttack = false;
			MyMouthTentacle.GotoState( 'MAttackA' );
		}
		else
		{
			MyMouthTentacle.bNewAttack = true;
			MyMouthTentacle.GotoState( 'MAttackA' );
		}

		if( Physics != PHYS_Swimming )
			FinishAnim( 0 );

		MyMouthTentacle.Destroy();
		MyMouthTentacle = None;

		SetEnemy( OldEnemy );
		PlayToWaiting();
	}

	// TEMPORARY
Ending:

	Sleep( 0.15 );
	ChooseAttackState();
}

/*-----------------------------------------------------------------------------
	Melee combat state: Handles punching and kicking...
-----------------------------------------------------------------------------*/
state MeleeCombat extends Attack
{
	ignores Bump, SeePlayer;

	function PlayMeleeCombatPunch()
	{
		local float Decision;
		local float TweenTime;

		Decision = Rand( 3 );
		HeadTrackingActor = Enemy;

		if( Physics == PHYS_Swimming )
			TweenTime = 0.22;
		else
			TweenTime = 0.1;

		if( bShieldUser )
		{
			PlayTopAnim( 'None' );
			PlayAllAnim( 'A_ShieldBash',, TweenTime, false );
			return;
		}
		
		if( Physics != PHYS_Swimming )
		{
			if( Decision == 0 )
				PlayTopAnim( 'T_Punch1',, TweenTime, false );
			else if( Decision == 1 )
				PlayTopAnim( 'T_Punch2',, TweenTime, false );
			else if( Decision == 2 )
				PlayTopAnim( 'T_Punch4',, TweenTime, false );
			else 
				PlayTopAnim( 'T_Punch1',, TweenTime, false );
		}
		else
			PlayBottomAnim( 'B_SwimKickWade',, 0.22, true );
	}

	function PlayMeleeCombatKick()
	{
		PlayAllAnim( 'A_Kick_Front',, 0.2, false );
	}
	
	function AnimEndEx( int Channel )
	{}

Begin:

	TurnToward( Enemy );

Fighting:

	if( !bShieldUser )
		PlayFightIdle();

	if( MeleeWithinRange() )
	{	
		if( FRand() < 0.75 && !bArmless )
		{
			PlayMeleeCombatPunch();
			if( bShieldUser )
				FinishAnim( 0 );
			else
				FinishAnim( 1 );
		}
		else if( Physics != PHYS_Swimming )
		{
			PlayMeleeCombatKick();
			FinishAnim( 0 );
		}

		if( !bShieldUser )
			PlayFightIdle();
		
		Sleep( 0.2 );
		Goto( 'Begin' );
	}
	else
	{
		StopMoving();
		PlayToWaiting( 0.12 );
		PlayWeaponIdle( 0.12 );
		Sleep( 0.12 );
		ChooseAttackState();	
	}
}

/*-----------------------------------------------------------------------------
	Snatched effects state: Handles iterations if different snatched effects
							face/body skins until "fully" snatched and small
							tentacles protruding from bodies/faces...
-----------------------------------------------------------------------------*/
state SnatchedEffects
{
	ignores SeePlayer, Bump, EnemyNotVisible, HearNoise;

	function BeginState()
	{
		local MeshDecal a;
		local MeshInstance Minst;
		local int bone;

		bCanTorsoTrack = false;

		if( self.IsA( 'EDFGrunts' ) )
			bUseSnatchedEffects = true;

		if( MyShoulderTentacle2 == None )
		{
			MyShoulderTentacle2 = CreateTentacle( TentacleOffsets.LeftShoulderOffset, TentacleOffsets.LeftShoulderRotation, 'Chest' );
			MyShoulderTentacle2.GotoState( 'ShoulderDamageTentacle' );
		}

		if( MyShoulderTentacle1 == None )
		{
			MyShoulderTentacle1 = CreateTentacle( TentacleOffsets.RightShoulderOffset, TentacleOffsets.RightShoulderRotation, 'Chest' );
			MyShoulderTentacle1.GotoState( 'ShoulderDamageTentacle' );
		}

		if( MiniTentacle1 == None && Mesh != DukeMesh'EDF1' && Mesh != DukeMesh'EDF2' && Mesh != DukeMesh'EDF2Desert' && Mesh != DukeMesh'EDF3' && Mesh != DukeMesh'EDF3Desert' 
			&& Mesh != DukeMesh'EDF6' && Mesh != DukeMesh'EDF6Desert' )
		{
			MiniTentacle1 = Spawn( class'TentacleSmall', self );
			MiniTentacle1.AttachActorToParent( self, true, true );
			MiniTentacle1.MountAngles.Pitch = -20384;
			MiniTentacle1.MountAngles.Yaw = 16384;
			MiniTentacle1.MountOrigin.Y = -0.3;
			MiniTentacle1.MountOrigin.Z = -1.5;
			MiniTentacle1.MountType = MOUNT_MeshBone;
			MiniTentacle1.MountMeshItem = 'Pupil_L';
			MiniTentacle1.bHidden = false;
			Minst = GetMeshInstance();
			Bone = Minst.BoneFindNamed( 'Pupil_L' );
			Spawn( class'dnParticles.dnBloodFX', self,, Minst.MeshToWorldLocation( Minst.BoneGetTranslate( Bone, true, false ) ), Minst.MeshToWorldRotation( Minst.BoneGetRotate( Bone ) ) * -1 );
		}

		if( MiniTentacle2 == None )
		{
			MiniTentacle2 = Spawn( class'TentacleSmall', self );
			MiniTentacle2.AttachActorToParent( self, true, true );
			MiniTentacle2.MountAngles.Pitch = -20384;
			MiniTentacle2.MountAngles.Yaw = 16384;
			MiniTentacle2.MountOrigin.X = 2.000000;
			MiniTentacle2.MountOrigin.Y = 2.000000;
			MiniTentacle2.MountOrigin.Z = -2.000000;
			MiniTentacle2.MountAngles.Pitch = -12384;
			MinITentacle2.MountAngles.Yaw=19384;
			MiniTentacle2.MountType = MOUNT_MeshBone;
			MiniTentacle2.MountMeshItem = 'Neck';
			MiniTentacle2.bHidden = false;
		}

		if( MiniTentacle3 == None )
		{
			MiniTentacle3 = Spawn( class'TentacleSmall', self );
			MiniTentacle3.AttachActorToParent( self, true, true );
			MiniTentacle3.MountAngles.Pitch = -20384;
			MiniTentacle3.MountAngles.Yaw = 16384;
			MiniTentacle3.MountOrigin.X = 2.000000;
			MiniTentacle3.MountOrigin.Y = -2.000000;
			MiniTentacle3.MountOrigin.Z = -2.000000;
			MiniTentacle3.MountAngles.Pitch = -20384;
			MinITentacle3.MountAngles.Yaw=19384;
			MiniTentacle3.MountType = MOUNT_MeshBone;
			MiniTentacle3.MountMeshItem = 'Neck';
			MiniTentacle3.bHidden = false;
		}

		if( MiniTentacle4 == None && Mesh != DukeMesh'EDF1' && Mesh != DukeMesh'EDF1Desert' && Mesh != DukeMesh'EDF2' && Mesh != DukeMesh'EDF2Desert' && Mesh != DukeMesh'EDF3' && Mesh != DukeMesh'EDF3Desert' 
			&& Mesh != DukeMesh'EDF6' && Mesh != DukeMesh'EDF6Desert' )
		{
			MiniTentacle4 = Spawn( class'TentacleSmall', self );
			MiniTentacle4.AttachActorToParent( self, true, true );
			MiniTentacle4.MountAngles.Pitch = -20384;
			MiniTentacle4.MountAngles.Yaw = 16384;
			MiniTentacle4.MountOrigin.Y = 0.300000;
			MiniTentacle4.MountOrigin.Z = -1.500000;
			MiniTentacle4.MountAngles.Pitch = -12384;
			MinITentacle4.MountAngles.Yaw=16384;
			MiniTentacle4.MountType = MOUNT_MeshBone;
			MiniTentacle4.MountMeshItem = 'Pupil_R';
			MiniTentacle4.bHidden = false;
		}

		if( MiniTentacle1 != None )
			MiniTentacle1.GotoState( 'Swinging' );

		if( MiniTentacle2 != None )
			MiniTentacle2.GotoState( 'Swinging' );

		if( MiniTentacle3 != None )
			MiniTentacle3.GotoState( 'Swinging' );

		if( MiniTentacle4 != None )
			MiniTentacle4.GotoState( 'Swinging' );
	}

	function Timer( optional int TimerNum )
	{}


Begin:
	StopMoving();
	bSnatched = true;
	SetSnatchedFace( 3 );
	SetSnatchedParts( 3 );
	
	if( bHateWhenSnatched )
	{
		HateTag = 'DukePlayer';
		TriggerHate();
	}
	else if( bSnatchedAtStartup )
		WhatToDoNext( '','' );
	else
		GotoState( NextState );
}

/*-----------------------------------------------------------------------------
	Cover state:			Handles grunts seeking cover.
-----------------------------------------------------------------------------*/
state NewCover
{
	ignores EnemyNotVisible, SeePlayer;

	function NavigationPoint GetClosestEmergencyPoint( optional float MinDistance )
	{
		local NavigationPoint NP, ClosestNP;
		local actor HitActor;
		local vector HitNormal, HitLocation;

		foreach allactors( class'NavigationPoint', NP )
		{
			if( !NP.Taken )
			{
				if( ClosestNP == None )
				{
					if( VSize( Location - NP.Location ) > MinDistance && NavigationPointFree( NP ) )
						ClosestNP = NP;
				}
				else
				{
					if( VSize( NP.Location - Location ) < VSize( ClosestNP.Location - Location ) && NavigationPointFree( NP ) )
					{
						if( VSize( Location - ClosestNP.Location ) > MinDistance )
							ClosestNP = NP;
					}
				}	
			}
		}

		if( ClosestNP != None )
		{
			ClosestNP.Taken = true;
			return ClosestNP;
		}
		else
			return None;
	}

	function SeePlayer( actor SeenPlayer )
	{}

	function BeginState()
	{}

	function NavigationPoint GetClosestCoverPoint( optional float MinDistance )
	{
		local NavigationPoint NP, ClosestNP;
		local actor HitActor;
		local vector HitNormal, HitLocation;

		foreach allactors( class'NavigationPoint', NP )
		{
			if( !NP.Taken )
			{
				if( NP.bCoverPoint || NP.bDuckPoint )
				{
					if( ClosestNP == None )
					{
						if( VSize( Location - NP.Location ) > MinDistance && NavigationPointFree( NP ) )
							ClosestNP = NP;
					}
					else
					{
						if( VSize( NP.Location - Location ) < VSize( ClosestNP.Location - Location ) && NavigationPointFree( NP ) )
						{
							if( VSize( Location - ClosestNP.Location ) > MinDistance )
								ClosestNP = NP;
						}
					}	
				}
			}
		}

		if( ClosestNP != None )
		{
			ClosestNP.Taken = true;
			return ClosestNP;
		}
		else
			return None;
	}

	function NavigationPoint GetInitialCoverPoint()
	{
		local NavigationPoint NP;
		local Actor HitActor;
		local vector HitNormal, HitLocation;

		foreach allactors( class'NavigationPoint', NP, InitialCoverTag )
		{
			return NP;
		}
	}

	function HitWall(vector HitNormal, actor Wall)
	{
		if( Physics == PHYS_Falling )
			return;
		
		if( Wall.IsA( 'Mover' ) && Mover( Wall ).HandleDoor( self ) )
		{
			if( SpecialPause > 0 )
				Acceleration = vect( 0,0,0 );

			//GotoState( 'Patrolling', 'SpecialNavig' );
			return;
		}

		Focus = Destination;

		if( PickWallAdjust() )
		{
			GotoState( 'NewCover', 'AdjustFromWall' );
		}
		else
		{
			MyCoverPoint = none;
			ChooseAttackState();
		}
	}

	function NavigationPoint FindCoverPoint()
	{
		local float MinCosAngle, CosANgle, DistanceBetweenActors;
		local NavigationPoint NP;
		local vector VectorFromNPCToNP, VectorFromNPCToEnemy;
		local float MaxRadiusToConsider;
		local float MinRadiusToConsider;
		local NavigationPoint BestActor;

		MaxRadiusToConsider = 1024;
		MinRadiusToConsider = 96;
		MinCosAngle = 0.1;

		for( NP = Level.NavigationPointList; NP != None; NP = NP.NextNavigationPoint )
		{
			if( NP.bCoverPoint && NP.ExtraCost <= 200 && !NP.Taken )
			{
				DistanceBetweenActors = VSize( NP.Location - Location );

				if( DistanceBetweenActors <= MaxRadiusToConsider && DistanceBetweenActors >= MinRadiusToConsider )
				{
					VectorFromNPCToNP = NP.Location - Location;
					VectorFromNPCToEnemy = Enemy.Location - Location;

					if( !NP.Taken && ActorReachable( NP ) )
					{
						if( NP.bDuckPoint && NP.bCoverPoint && NP.ExtraCost <= 200 && !NP.Taken && EvaluateDuckPoint( NP.Location ) )
						{	
							if( VSize( VectorFromNPCToEnemy ) > 72 )
							{
								NP.Taken = true;
								return NP;
							}
						}

						CosAngle = Normal( VectorFromNPCToNP ) dot Normal( VectorFromNPCToEnemy );

						if( CosAngle < MinCosAngle || NP.bDuckPoint )
						{
							if( NavigationPointFree( NP ) )
							{
								MinCosAngle = CosAngle;
								BestActor = NP;
								BestActor.Taken = true;
							}
						}
					}
				}
			}
		}

		return BestActor;
	}

	function bool NavigationPointFree( navigationPoint NP )
	{
		local actor A;

		foreach NP.radiusactors( class'Actor', A, 72 )
		{
			if( ( A.IsA( 'Pawn' ) && Pawn( A ) != Self ) && !NP.Taken )
			{
				return false;
			}
		}
		return true;
	}

	function NavigationPoint GetCoverPoint()
	{
		local NavigationPoint NP;
		
		foreach radiusactors( class'NavigationPoint', NP, 3000 )
		{
			if( NP != None && !NP.Taken && NP.bCoverPoint )
			{
				if( VSize( NP.Location - Enemy.Location ) > VSize( Enemy.Location - Location ) )
				{
					return NP;
				}
			}
		}
	}

Begin:

	StopFiring();
	StopMoving();

	if( GetPostureState() == PS_Crouching )
		HandleCrouching();
	else
		PlayToWaiting();

	if( bCoverOnAcquisition )
	{
		bCoverOnAcquisition = false;
		MyCoverPoint = GetClosestCoverPoint( 2 );
	}
	else if( !bUseInitialCoverTag )
		MyCoverPoint = FindCoverPoint();
	else
	{
		MyCoverpoint = GetInitialCoverPoint();
		bUseInitialCoverTag = false;

		if( MyCoverPoint == None )
			ChooseAttackState();
	}

	if( MyCoverPoint == None )
		ChooseAttackState();
	else
		Destination = MyCoverPoint.Location;

Moving:

	if( bAtCoverPoint || bAtDuckPoint )
	{
		bAtCoverPoint = false;
		bAtDuckPoint = false;
		MyCoverPoint.Taken = false;
	}

	if( LineOfSightTo( MyCoverPoint ) && ActorReachable( MyCoverPoint ) )
	{
		PlayToRunning();
		MoveToward( MyCoverPoint, GetRunSpeed() );

		if( VSize( Location - MyCoverPoint.Location ) < MyCoverPoint.OffsetDistance )
		{
			StopMoving();
			PlayToWaiting();
			TurnToward( Enemy );
			Sleep( FRand() );
			Goto( 'CoverReached' );
		}
	}
	else
	{
		if( MyCoverPoint == None )
			ChooseAttackState();

		if( !FindBestPathToward( MyCoverPoint, true ) )
				ChooseAttackState();
		else
		{
			PlayToRunning();
			MoveTo( Destination, GetRunSpeed() );

			if( VSize( Location - MyCoverPoint.Location ) < MyCoverPoint.OffsetDistance )
			{
				StopMoving();
				PlayToWaiting();
				Sleep( FRand() );
				Goto( 'CoverReached' );
			}
			else
				Goto( 'Moving' );
		}
	}

	Goto( 'Moving' );

SpecialNavig:
	NotifyMovementStateChange( MS_Running, MS_Waiting );

	if ( MoveTarget == None )
		MoveTo( Destination, GetRunSpeed() );
	else
		MoveToward( MoveTarget, GetRunSpeed() );

	Goto( 'Moving' );

AdjustFromWall:

	PlayToRunning();
	MoveTo( Destination, GetRunSpeed() );

	Destination = Focus;

	if( MoveTarget != None )
		Goto( 'SpecialNavig' );
	else
		Goto( 'Moving' );

CoverReached:

	if( myCoverPoint.bSnipePoint && bSniper )
		GotoState( 'Sniping' );
	else if( myCoverPoint.bDuckPoint )
		bAtDuckPoint = true;
	else
		bAtCoverPoint = true;

	TurnToward( Enemy );

	if( !bSteelSkin )
		SpeechCoordinator.RequestSound( self, 'CoverPoint' );

	ChooseAttackState();
}

/*-----------------------------------------------------------------------------
	WaitingForEnemy State. 
-----------------------------------------------------------------------------*/
state WaitingForEnemy
{
	ignores EnemyNotVisible;

	function SeePlayer( actor SeenPlayer )
	{
		if( bForcedAttack && Enemy != None )
			return;

		if( bFixedEnemy )
			return;

		if( SeenPlayer == Enemy || ( Enemy == None ) )
		{
			Enemy = SeenPlayer;
			ChooseAttackState();
		}
	}

	function EndState()
	{
		bCanSayPinDownPhrase = true;
	}

	function BeginState()
	{
		Enable( 'SeePlayer' );
	
		if( Enemy.IsA( 'AIPawn' ) )
			Disable( 'SeeMonster' );
	}

	function SawEnemy()
	{
		//if( bFixedEnemy )
		GotoState( 'Attacking' );
	}

HandleCover:

	if( bAtCoverpoint )
	{
		if( PostureState == PS_Crouching && !bFixedPosition && !bAtDuckPoint )
			HandleCrouching();

		Enable( 'SeePlayer' );

EvaluateCoverDist:

		if( PostureState == PS_Standing && MyCoverPoint.bExitOnDistance )
		{
			if( VSize( Location - Enemy.Location ) > MyCoverPoint.ExitDistance )
			{
				bAtDuckPoint = false;
				bAtCoverPoint = false;

				GotoState( 'Hunting' );
			}
		}

		if( PostureState == PS_Standing && MyCoverPoint.bExitWhenClose )
		{
			if( VSize( Location - Enemy.Location ) < 72 )
			{
				bAtCoverPoint = false;
				bAtDuckPoint = false;
				bCoverOnAcquisition = true;

				GotoState( 'NewCover' );
			}
		}

		Sleep( 1.5 );
		Goto( 'EvaluateCoverDist' );
	}

Begin:

	/*if( bSightlessFire )
	{
		if( FRand() < 0.33 && !bSteelSkin && bCanSayPinDownPhrase )
		{
			SpeechCoordinator.RequestSound( self, 'PinDownFire' );
			bCanSayPinDownPhrase = false;
		}

		bReadyToAttack = true;
		bCanFire = true;
		bFire = 1;
		PlayRangedAttack();
		Sleep( FRand() * 0.2 );
		Goto( 'Begin' );
	}*/

	PlayWeaponIdle();
	StopMoving();
	StopFiring();

	if( bAtCoverPoint )
		Goto( 'HandleCover' );
}

/*-----------------------------------------------------------------------------
	ControlledCombat State. 
-----------------------------------------------------------------------------*/
state ControlledCombat
{
	ignores SeePlayer, SeeMonster;

	/*
	if (PickWallAdjust())
	{
		if ( Physics == PHYS_Falling )
			SetFall();
		else
			GotoState('ControlledCombat', 'AdjustFromWall');
	}
	else
	{
		PlayToWaiting( 0.12 );
		MoveTimer = -1.0;
	}

	}

	function Bump( actor Other )
	{
	}
	*/

	function bool CanDirectlyReach( actor ReachActor )
	{
		local vector HitLocation,HitNormal;
		local actor HitActor;

		HitActor = Trace( HitLocation, HitNormal, ReachActor.Location, Location, true );
		return false;
	}

	function AnimEndEx( int Channel )
	{
	}

	function Bump( actor Other )
	{
		StopMoving();
		PlayToWaiting( 0.12 );
		ChooseAttackState();
	}

	function HitWall( vector HitNormal, actor Wall )
	{
		StopMoving();
		PlayToWaiting( 0.12 );
		ChooseAttackState();
	}

	function BeginState()
	{	
		HeadTrackingActor = None;
		bCanTorsoTrack = false;
	}

Stand:

	HandleCrouching();
	Sleep( 0.15 );
	ChooseAttackState();
	
Crouch:

	bIntoCrouch = true;

	SetPostureState( PS_Crouching );

	bCrouchShiftingDisabled = true;

	PlayToCrouch();
	FinishAnim( 2 );

	bIntoCrouch = false;

	SetCrouchDisabled();
	PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	ChooseAttackState();
	
AdjustFromWall:

	Destination = Focus; 
	StrafeTo( Destination, Focus );

	Goto('MoveToPoint');

MoveToPoint:

	if( !bSteelSkin )
		SpeechCoordinator.RequestSound( self, 'CoverPoint' );

	if( GetPostureState() == PS_Crouching )
		HandleCrouching();

	if( bWaitForOrder )
	{
	    if( Enemy != None )
			TurnToward( Enemy );

		sleep( 0.5 );

		bWaitForOrder = false;
	}

	if( VSize( CurrentCoverSpot.Location - Location ) > 32 && !ActorReachable( CurrentCoverSpot ) )
	{
		if( !FindBestPathToward( CurrentCoverSpot, true ) )
		{
			PlayToWaiting();

			GotoState( 'WaitingForEnemy' );
		}
		else
		{
			PlayToRunning();

			//MoveTo( Destination - 64 * Normal( Location - Destination ), GetRunSpeed() );

			CurrentCoverSpot.bOccupied = true;
			CurrentCoverSpot.OccupiedBy = self;

			MoveTo( Destination, GetRunSpeed() );
		}
	}
	else
	{ 
		CurrentCoverSpot.bOccupied = true;
		CurrentCoverSpot.OccupiedBy = self;

DirectlyReach:

		if( VSize( CurrentCoverSpot.Location - Location ) > 32 )
		{
			PlayTopAnim( 'None' );
			PlayToRunning();

			MoveTo( Location - 64 * Normal( Location - CurrentCoverSpot.Location ), GetRunSpeed() );
		}
		else if( VSize( CurrentCoverSpot.Location - Location ) <= 32 ) 
			Goto( 'CoverReached' );
	}

	if( VSize( Location - CurrentCoverSpot.Location ) < 32 )
		Goto( 'CoverReached' );
	else
		Goto( 'MoveToPoint' );

Begin:

	//PlayTopAnim( 'None' );

	if( !MyCombatController.bSleeping )
	{
		MyCombatController.CombatDecision( self );

		if( CurrentCoverSpot != None )
			ChooseAttackState();
	}
	else
	{
		// BIG HACK FIX ME
		Sleep( 0.25 );

		ChooseAttackState();
	}

	ChooseAttackState();

CoverReached:

	//if( CoverController == None )
	//{

	if( bGottaReload )
	{
		StopMoving();
		TurnToward( Enemy );
		PlayToWaiting( 0.12 );
		GotoState( 'Reloading' );
	}

	if( CurrentCoverSpot.MaxCampTime > 0.0 )
	{
		SetCallBackTimer( CurrentCoverSpot.MaxCampTime, false, 'CampingTimer' );
		bCamping = true;
	}

	StopMoving();
	PlayToWaiting( 0.12 );

	TurnToward( Enemy );

	if( !bSteelSkin )
		SpeechCoordinator.RequestSound( self, 'CoverReached' );

	ChooseAttackState();
}


state GiveOrder
{
	ignores EnemyNotVisible, SeePlayer, SeeMonster;

	function BeginSTate()
	{
	}

Begin:

	StopMoving();
	bFire = 0;
	Weapon.GotoState( 'Idle' );
	PlayToWaiting( 0.12 );

	HeadTrackingActor = OrderTarget;
//	TurnTo( HeadTrackingActor.Location );

	PlayTopAnim( 'T_HandS_Advance',, 0.12, false, true );
	FinishAnim( 1 );

	Grunt( OrderTarget ).bWaitForOrder = false;
	HeadTrackingActor = Enemy;

	PlayToWaiting( 0.14 );
	PlayWeaponIdle();
	Sleep( 0.12 );

	//GotoState( 'AttackM16' );
	ChooseAttackState();
}

/*-----------------------------------------------------------------------------
	TransitionToCrouch State. 
-----------------------------------------------------------------------------*/
state TransitionToCrouch
{
	function BeginState()
	{
		log( self$" entered TransitionToCrouch state" );
		StopMoving();
	}

Begin:
	StopMoving();
	bIntoCrouch = true;
	PlayToCrouch();
	FinishAnim( 2 );
	bIntoCrouch = false;
	SetCrouchDisabled();
	PlayBottomAnim( 'B_KneelIdle',, 0.13, true );
	GotoState( NextState );
}

/*-----------------------------------------------------------------------------
	Attack state: Pistol 
-----------------------------------------------------------------------------*/
state ShieldAttackPistol extends Attack
{
	function SeePlayer( actor Seen )
	{
		if( TempEnemy != None )
		{
			if( Enemy.IsA( 'AITempTarget' ) )
				Enemy.Destroy();

			Enemy = Seen;
			Target = Seen;
			TempEnemy = None;

			Disable( 'SeePlayer' );
			Enable( 'EnemyNotVisible' );
		}

		Super.SeePlayer( Seen );
	}


	function Bump( actor Other )
	{
		if( PlayerPawn( Other ) != None )
		{
			//MyCombatController.EncroachedGrunt( CurrentCoverSpot, self );
			//Disable( 'Bump' );
			ChooseMeleeAttackState();
		}
	}

	function BeginState()
	{
		PlayToWaiting( 0.12 );
		Super.BeginState();
	}

Begin:

	if( FRand() < 0.25 && !bSteelSkin && bCanSayAttackPhrase )
	{
		SpeechCoordinator.RequestSound( self, 'RangedAttack' );
		bCanSayAttackPhrase = false;
		SetCallBackTimer( 2.0, false, 'EnableAttackPhrase' );
	}

	if( !MustTurn() )
	{
		PlayToWaiting( 0.12 );
		PlayWeaponIdle();
	}

	if( TempEnemy == None )
		Disable( 'SeePlayer' );
	else
		Enable( 'SeePlayer' );

	Enable( 'AnimEnd' );

	RotationRate.Yaw = 75000;
	DesiredRotation = rotator( HeadTrackingActor.Location - Location );

	dnWeapon( Weapon ).FireAnim.AnimSeq = '';

Turning:

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	if( !IsAnimating( 1 ) )
	{
		StopFiring();

		if( !IsAnimating( 0 ) )
			PlayToWaiting( 0.12 );

		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );
	}

	DesiredRotation = rotator( HeadTrackingActor.Location - Location );

	if( MustTurn() )
	{
		StopFiring();

		bIsTurning = true;

		Sleep( 0.1 );
		Goto( 'Begin' );
	}

	bReadyToAttack = true;

	if( GetSequence( 1 ) == '' )
	{
		PlayWeaponIdle();
		Sleep( 0.5 );
	}

DoneTurn:
		// log( self$" AttackPistol begin Label 5" );

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	StopFiring();

	/*
	if( !bKneelAtStartup && GetPostureState() == PS_Crouching )
	{
		bIntoCrouch = true;
		broadcastmessage( "PLAYTOSTAND 1" );
		PlayToStanding();
		FinishAnim( 2 );
		bIntoCrouch = false;
		SetPostureState( PS_Standing );

		PlayToWaiting( 0.35 );
		Sleep( 0.15 );
	}
	*/

	bIsTurning = false;

	Sleep( 0.25 );

Firing:

	if( SafeToCrouch() && GetPostureState() != PS_Crouching && !MustTurn( Enemy ) && !bCrouchShiftingDisabled && FRand() < 0.6 )
	{
		TransitionCrouch();
	}

	/*
	else if( GetPostureState() == PS_Crouching )
	
	if( MustTurn( Enemy ) && FRand() < 0.5 )
		Goto( 'StandUp' );
	*/

	else if( !bCrouchShiftingDisabled && GetPostureState() == PS_Crouching )
	{
		HandleCrouching();
	}
	else if( !bDodgeSidestepDisabled && FRand() < 0.25 && GetPostureState() != PS_Crouching && !MustTurn( Enemy ) ) //&& VSize( Location - Enemy.Location ) > 256 )
	{
		SetDodgeDisabled();
		GotoState( 'DodgeSideStep' );
	}

	if( Weapon.GottaReload() )
	{
		// Necessary or not?
		//if( CurrentCoverSpot == None && MyCombatController.CheckLastOrderTime( self ) )
		//{
		//	 // // // // log( Going to controlledcombat 4 for "$self );
		//	GotoState( 'ControlledCombat' );
		//}
		//else
		//{
			NextState = GetStateName();
			NextLabel = 'AfterFire';
			GotoState( 'Reloading' );
		//}
	}

	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );

	dnWeapon( Weapon ).FireAnim.AnimTween = 0.24;

	PlayWeaponIdle();
	Disable( 'AnimEnd' );
	PlayTopAnim( 'T_ShieldFireIn',, 0.1, true );
	FinishAnim( 1 );

ShieldFireLoop:

	MyShield.bProjTarget = false;

	PlayTopAnim( 'T_ShieldFire',, 0.12, false, false, false );
	PlayRangedAttack();

	Weapon.ClientSideEffects( false );

	StopFiring();
	FinishAnim( 1 );

	MyShield.bProjTarget = true;

	if( FRand() < 0.5 )
	{
		PlayTopAnim( 'T_ShieldOutIdle',, 0.12, true );
		Sleep( 0.1 + ( FRand() * 0.1 ) );
		Goto( 'ShieldFireLoop' );
	}
	
	PlayTopAnim( 'T_ShieldFireOut',, 0.12, false );

	FinishAnim( 1 );

	PlayWeaponIdle( 0.12 );
	Enable( 'AnimEnd' );
	Sleep( 0.1 + ( FRand() * 0.1 ) );

AfterFire:
	HandleEncroached();
	HandleAfterFire(GetStateName(),'Begin');
}

/*-----------------------------------------------------------------------------
	Following state
	Dont mind me...just casually dropping in NPC's entire following state
-----------------------------------------------------------------------------*/
state Following
{
	//ignores SeeMonster;
	function Used( actor Other, Pawn EventInstigator )
	{
		FollowTag = '';
		FollowActor = None;
		GotoState('Idling');
		SpeechCoordinator.RequestSound( self,'CoverReached' );

	}
	function SeeMonster( actor Seen )
	{
		//FollowTag = '';
		//FollowActor = None;
		Enemy = Seen;
		HandleSeeMonster( Seen );
	}

	function MayFall()
	{}

	function Bump( actor Other )
	{
		local vector VelDir, OtherDir;
		local float speed, dist;
		local Pawn P,M;
		local bool bDestinationObstructed, bAmLeader;
		local int num;

		P = Pawn( Other );
		if( P != None )
		{
			Disable( 'Bump' );
			GotoState( 'Following', 'GetOutOfWay' );
		}

		if ( TimerRate[ 0 ] <= 0 )
			setTimer( 0.2, false );
	}

	function HitWall( vector HitNormal, actor HitWall )
	{
		Focus = Destination;
		if ( PickWallAdjust() )
		{
			if ( Physics == PHYS_Falling )
				SetFall();
			else
				GotoState('Following', 'AdjustFromWall');
		}
		else
			MoveTimer = -1.0;
	}

	function BeginState()
	{
	}

	function Timer( optional int TimerNum )
	{
		local actor HitActor;
		local vector HitLocation, HitNormal;
		local AIPawn P;
		local bool bFound;
		
		if( TimerNum == 3 )
		{
			Enable( 'Bump' );
			return;
		}

		if( !PlayerCanSeeMe() )
		{
			DesiredRotation = Pawn( FollowActor ).ViewRotation;
			DesiredRotation.Pitch = 0;
		}
		else
		{
			if( Enemy == None )
				EnemyNearby();
		}

		if( !CloseEnough() )
			GotoState( 'Following', 'Begin' );
		else
			GotoState( 'Following', 'Waiting' );
	}

	function CowerEvent()
	{
		Disable( 'Timer' );
		GotoState( 'Following', 'CowerEvent' );
	}

	function EnemyNearby()
	{
		local Pawn P;

		foreach radiusactors( class'Pawn', P, AggressionDistance )
		{
			if( P.IsA( 'AIPawn' ) && AIPawn( P ).bAggressiveToPlayer && CanSee( P ) )
			{
				Enemy = P;
				ChooseAttackState();
				break;
			}
		}
	}
	
	function bool CanDirectlyReach( actor ReachActor )
	{
		local vector HitLocation,HitNormal;
		local actor HitActor;

		HitActor = Trace( HitLocation, HitNormal, FollowActor.Location + vect( 0, 0, -19 ), Location + vect( 0, 0, -19 ), true );
		if( HitActor != None )
		{
			if( HitActor == FollowActor && LineOfSightTo( FollowActor ) )
				return true;
		}

		return false;
	}

	function bool CanSeePawnFrom( vector aLocation, Pawn CheckPawn, optional float NewEyeHeight, optional bool bUseNewEyeHeight )
	{
		local actor HitActor;
		local vector HitNormal, HitLocation, HeightAdjust;

		if( bUseNewEyeHeight )
			HeightAdjust.Z = NewEyeHeight;
		else
			HeightAdjust.Z = BaseEyeHeight;

		HitActor = Trace( HitLocation, HitNormal, CheckPawn.Location, aLocation + HeightAdjust, true );

		if( HitActor == CheckPawn )
			return true;

		return false;
	}


GetOutOfWay:

	if( FollowActor.bIsPawn )
	{
		SetTimer( 0.25, false, 3 );

		if( FRand() < 0.5 )
			Destination = FollowActor.Location + ( 96 * vect( 0, -1, 0 ) ) * vector( Pawn( FollowActor ).ViewRotation );
		else
			Destination = FollowActor.Location + ( 96 * vect( 0, 1, 0 ) ) * vector( Pawn( FollowActor ).ViewRotation );

		if( !PointReachable( Destination ) )
			Destination *= -1;

		PlayToWalking();
		MoveTo( Destination );
		PlayToWaiting();
	} 
	
AdjustFromWall:
	TurnTo( Destination );
	StrafeTo(Destination, Focus); 
	Destination = Focus; 
	Goto('Begin');

Waiting:
		if (Enemy != None)
		{
			ChooseAttackState();
		}
	StopMoving();
	PlayToWaiting();
	Sleep( 1.0 );
	if( FollowTag == '' )
	{
		if(Enemy == None && NextState == '' || NextState == 'Following' )
			NextState = 'Idling';
		if( bWanderAfterFollow )
			NextState = 'Wandering';
		GotoState( NextState );
	}
	Goto( 'Begin' );

Begin:
	if( GetSequence( 2 ) != '' )
		PlayBottomAnim( 'None' );
	Enable( 'Timer' );
	if(Enemy != None)
	ChooseAttackState();
	if( FollowTag == '' )
	{

		if( NextState == '' || NextState == 'Following' )
			NextState = 'Idling';
		if( bWanderAfterFollow )
			NextState = 'Wandering';
		GotoState( NextState );
	}

Moving:

	if( Enemy != None )
		ChooseAttackState();

	Sleep( FRand() * 0.5 );

	if( VSize( FollowActor.Location - Location ) > 128 && !CanDirectlyReach( FollowActor ) )
	{
		if( !FindBestPathToward( FollowActor, true ) )
		{
			PlayToWaiting();
			Goto( 'Waiting' );
		}
		else
		{
			PlayToRunning();
			HeadTrackingActor = MoveTarget;
			MoveTo( Destination, GetRunSpeed() );

			if( VSize( FollowActor.Location - Location ) <= 128 )
				Goto( 'FollowReached' );
			else
				Goto( 'Moving' );
		}
	}
	else if( CanDirectlyReach( FollowActor ) && VSize( FollowActor.Location - Location ) > 128 )
	{
		PlayToRunning();
		HeadTrackingActor = MoveTarget;
		//MoveTo( Location - 64 * Normal( Location - FollowActor.Location), GetRunSpeed() );
		MoveToward( FollowActor, GetRunSpeed() );
	}
	else if( VSize( FollowActor.Location - Location ) <= 128 ) 
		Goto( 'FollowReached' );

	Goto( 'Moving' );

FollowReached:

	if( Enemy != None )
		ChooseAttackState();

	StopMoving();
	PlayToWaiting();

	if( bStopWhenReached )
	{
		if( bWanderAfterFollow )
			NextState = 'Wandering';

		GotoState( NextState );
	}
	else
	{
		if( FRand() < 0.22 )
		{
			PlayTopAnim( 'None' );
			PlayAllAnim( 'A_IdleNervousFlashlightA',, 0.1, false );
			FinishAnim( 0 );
			PlayToWaiting();
		}

		SetTimer( 0.5, true );
	}
}

DefaultProperties
{
	bIgnorebList = true
  	bAggressiveToPlayer = true
    AggressionDistance = 1024
    bSnatched = true
    PreAcquisitionDelay = 0.150000
    InactiveStance = A_IdleStandInactive
    ActiveStance = A_IdleStandActive
    bNoHeightMod = true
    HeadTracking = ( RotationRate = ( Pitch = 40000, Yaw = 40000 ), RotationConstraints = ( Pitch = 6000, Yaw = 12000 ) )
    bVisiblySnatched = false
    VisibilityRadius = 90000
    bWeaponsActive = true
	MaxCoverDistance = 700
	MeleeRange=64.000000
    bCanAltFire = true
    bShadowCast = true
	bShadowReceive = true
}