class Buddy extends HumanNPC;

var Pawn MyBuddy;
var rotator 	AYaw1, AYaw2;
var vector 		LastSeenLocation;
var vector 		TurnDestination;
var(Animation) name WalkingAnim;
var(Animation) name WalkingCrouchAnim;
var(Animation) name RunningAnim;
Var(Animation) name IdlingAnim[4];
var(Animation) name PainAnims[8];
var(Animation) name DeathAnims[8];


function PostBeginPlay()
{
	local class<Weapon> WeapClass;
	local int i;
	
	Super.PostBeginPlay();
	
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

function bool CanDirectlyReach( actor ReachActor )
{
	local vector HitLocation,HitNormal;
	local actor HitActor;
	
	HitActor = Trace( HitLocation, HitNormal, ReachActor.Location, Location, true );
	
	if( HitActor == ReachActor )
	{
		return true;
	}
	
	return false;
}

function TriggerFollow( optional actor anActor )
{
	FollowActor = MyBuddy;
	GoToState('Following');
}


//ANIMATION
function PlayToWaiting( optional float TweenTime )
{
	PlayAllAnim( IdlingAnim[0], 1.0 , 0.1, true );
}
function PlayToRunning()
{
	local float Speed;
	
	Speed = 1.22;

	BaseEyeHeight = Default.BaseEyeHeight;
	PlayAllAnim(RunningAnim, 1.0 , 0.1, true );
}


function PlayToWalking()
{
	local meshinstance m;

	m = GetMeshInstance();
	
		if( bCrouching )
	{
		PlayAllAnim( WalkingCrouchAnim, 1.0 , 0.1, true );
		return;
	}
	
	if( !bBackPedaling )
		WalkingSpeed = Default.WalkingSpeed;
	
	if( WalkingAnim != '' )
	{
		PlayAllAnim( WalkingAnim,, 0.1, true );
		return;
	}
	 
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
//COMBAT

function HandleSeeMonster( actor SeenMonster )
{
	if( SeenMonster.IsA( 'AIPawn' ))
	{
		if(HumanNPC( SeenMonster ).bAggressiveToPlayer)
		{
			HeadTrackingActor = SeenMonster;
			Enemy = SeenMonster;
			TurnToward( SeenMonster );
			//Disable('SeeMonster');
			//GotoState( 'Acquisition' );
			GotoState('Combatant');
		}
	}
}

function HandleBeginAttack()
{
	local AIPawn P;

	if( Enemy == None )
	{
		foreach allactors( class'AIPawn', P )
		{
			if(P.bAggressiveToPlayer && LineOfSightTo(P)); Enemy = P;
			break;
		}
	}
	
	HiddenReload();

	HeadTrackingActor = Enemy;

	if( FRand() < 0.25)
	{
		SpeechCoordinator.RequestSound( self, 'RangedAttack' );
	}
	if( !MustTurn() )
	{
		PlayToWaiting( 0.12 );
	}


	RotationRate.Yaw = 75000;
	DesiredRotation = rotator( HeadTrackingActor.Location - Location );

	dnWeapon( Weapon ).FireAnim.AnimSeq = '';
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
function TakeDamage( int Damage, Pawn instigatedBy, vector hitlocation, vector momentum, class<DamageType> DamageType )
{
	//Do Fancier stuff in children.
	GotoState( 'TakeHit' );
}
//WEAPONS
function PlayRangedAttack()
{

	if( ( Enemy == None || Enemy.bDeleteMe ) || ( Enemy.IsA( 'Pawn' ) && Pawn( Enemy ).Health <= 0 ) )
	{
		if( !bSteelSkin )
			SpeechCoordinator.RequestSound( self, 'KilledDuke' );

		Enemy = None;
		bForcedAttack = false;
		HeadTrackingActor = None;

		PlayToWaiting();
		GotoState( NextState );

		return;
	}
	else if( CanFireAtEnemy() )
		FireWeapon();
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

function HiddenReload()
{
	dnWeapon( Weapon ).AmmoLoaded = dnWeapon( Weapon ).ReloadCount;
	
	if( dnWeapon( Weapon ).AltAmmoType == dnWeapon( Weapon ).AmmoType )
		dnWeapon( Weapon ).AltAmmoLoaded = dnWeapon( Weapon ).ReloadCount;

	dnWeapon( Weapon ).AltAmmoLoaded = dnWeapon( Weapon ).AltReloadCount;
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
// This won't work for all of the weapons, fix me.
function WeaponSoundOn()
{
	Weapon.bNoAnimSound = false;
	EndCallBackTimer( 'WeaponSoundOn' );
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

//STATES
state Combatant
{
function EndState()
	{
		
	}
	
Begin:
if(!LineOfSightTo(Enemy))
{
Goto('Moving');
}
else
{
	Goto('Attacking');
}
Moving:
	if(!FindBestPathToward(Enemy,True))
	{
		if(CanDirectlyReach(Enemy))
		{
			PlayToRunning();
			StrafeFacing(Location - 64 * Normal( Location - Enemy.Location),Enemy,GetRunSpeed());
			Goto('Firing');
		}
		else
		{
			Enemy = None;
			GotoState(NextState);
		}
	}
Attacking:
	HandleBeginAttack();
	Goto('Firing');

Firing:
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.24;
	StopMoving();
	if(CanDirectlyReach(Enemy))
		{
			PlayToRunning();
			StrafeFacing(Location - 64 * Normal( Location - Enemy.Location),Enemy,GetRunSpeed());
		}
	else
	{
	PlayAllAnim( 'attack', 1.0 , 0.01, true );
	}
	PlayRangedAttack();
	Weapon.ClientSideEffects( false );
	StopFiring();
	Sleep(0.33);
	Goto('Begin');	
}

function bool FindNavPoint()
{
	local NavigationPoint NP, ClosestNP;
	local actor HitActor;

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
			PlayToRunning();
			MoveTo( ClosestNP.Location, GetRunSpeed() );
			return true;
		}
	return false;
}

state Following
{
	function bool FindBestPathTo(vector desired, bool bClearPaths)
{
	local Actor path;
	local bool success;
	
	if ( specialGoal != None)
		desired = specialGoal.location;
	path = None;
	path = FindPathTo(desired,,bClearPaths); 
		
	success = (path != None);	
	if (success)
	{
		MoveTarget = path; 
		Destination = path.Location;
	}
	return success;
}
	
	function MayFall()
	{
		//// // // // // log( "Following MayFall" );
	}

		function SeeMonster( actor Seen )
	{
		//FollowTag = '';
		//FollowActor = None;
		NextState = GetStateName();
		HandleSeeMonster( Seen );
	}
	function Bump( actor Other )
	{
		local vector VelDir, OtherDir;
		local float speed, dist;
		local Pawn P,M;
		local bool bDestinationObstructed, bAmLeader;
		local int num;
		
		if(Mover(Other) != None)
		{
			PendingDoor = Mover(Other);
			GotoState('Following', 'SpecialNavig');
			return;
		}
		
		P = Pawn(Other);
		if( P != None )
		{
			Disable( 'Bump' );
			GotoState( 'Following', 'GetOutOfWay' );
		}
		

		if ( TimerRate[ 0 ] <= 0 )
		{
			setTimer( 0.2, false );
		}
	}

	function HitWall( vector HitNormal, actor HitWall )
	{
		if ( HitWall.IsA('Mover')  )
		{
			SpecialPause = 0.45;
			if ( SpecialPause > 0 )
			{
				StopMoving();
				NotifyMovementStateChange( MS_Waiting, MS_Walking );
			}
			PendingDoor = HitWall;
			GotoState('Following', 'SpecialNavig');
			return;
		}
		
		if (PickWallAdjust())
		{
			if ( Physics == PHYS_Falling )
				SetFall();
			else
				GotoState('Following', 'AdjustFromWall');
		}
		else
			FindNavPoint();
			//MoveTimer = -1.0;
	}

	function BeginState()
	{
		//// // // // // log( "--- Following state entered by "$self );
		//// // // // // log( "--- Follow actor is:" $FollowActor );
	}

	function bool CloseEnough()
	{
		if( VSize( Location - FollowActor.Location ) <= FollowOffset)
			return true;

		return false;
	}

/*	function Tick( float DeltaTime )
	{
		Super.Tick( DeltaTime );
	}
*/
	
	function Timer( optional int TimerNum )
	{
	//	if( !Pawn( FollowActor ).CanSee( self ) )
		if( !PlayerCanSeeMe() )
		{
			SetFlashlightUserRotation( false );
			DesiredRotation = Pawn( FollowActor ).ViewRotation;
		}
		else
		{
			SetFlashlightUserRotation( true );
			DesiredRotation.Pitch = 0;
		}

		if( !CloseEnough() )
			GotoState( 'Following', 'Begin' );
	}


SpecialNavig:
	DoorMover(PendingDoor).Trigger( self, self );	
	Sleep(SpecialPause);
	PlayToRunning();
	MoveTo(Destination,GetRunSpeed());
	SpecialPause = 0.0;
	Goto( 'Begin' );
	
GetOutOfWay:

	if( FollowActor.IsA( 'Pawn' ) )
	{
		if( FRand() < 0.5 )
			Destination = FollowActor.Location + ( 96 * vect( 0, -1, 0 ) ) * vector( Pawn( FollowActor ).ViewRotation );
		else
			Destination = FollowActor.Location + ( 96 * vect( 0, 1, 0 ) ) * vector( Pawn( FollowActor ).ViewRotation );

		PlayToWalking();
		MoveTo( Destination );
		PlayToWaiting();
	} 
	Enable( 'Bump' );

AdjustFromWall:
	//Enable('AnimEnd');
	TurnTo( Destination );
	StrafeTo(Destination, Focus); 
	Destination = Focus; 
	Goto('Begin');
	


Waiting:
	//FindNavPoint();
	StopMoving();
	PlayToWaiting();
	//MoverCheck();
	Sleep( 1.0 ); //This is disgusting... but it helps prevent runaway loops by cooling down the path check.

	if( FollowTag == '' )
	{
		if( NextState == '' || NextState == 'Following' )
		{
			NextState = 'Idling';
		}
		if( bWanderAfterFollow )
		{
			NextState = 'Wandering';
		}
		GotoState( NextState );
	}
		Goto('Begin');



Begin:
	if( FollowTag == '' )
	{
		if( NextState == '' || NextState == 'Following' )
		{
			NextState = 'Idling';
		}
		if( bWanderAfterFollow )
		{
			NextState = 'Wandering';
		}

		GotoState( NextState );
	}
	if(!CloseEnough())
		Goto('Moving');
	

Moving:
	if( VSize( FollowActor.Location - Location ) > 128 && !CanDirectlyReach( FollowActor ) )
	{
		if( !FindBestPathTo( FollowActor.Location, true ) )
		{
			Goto( 'Waiting' );
		}
		else
		{
			PlayToRunning();
			MoveTo( Destination, GetRunSpeed());
			if( VSize( Destination - Location ) <= 128)
			{
				Goto( 'FollowReached' );
			}
			else
			{
				Goto( 'Moving' );
			}
		}
	}
	else if( CanDirectlyReach( FollowActor ) && VSize( FollowActor.Location - Location ) > 128 )
	{
		PlayToRunning();
		MoveTo( Location - 64 * Normal( Location - FollowActor.Location), GetRunSpeed() );
	}
	else if( VSize( FollowActor.Location - Location ) <= 128) 
	{
		Goto( 'FollowReached' );
	}
	Goto( 'Moving' );


FollowReached:
	StopMoving();
	PlayToWaiting();
	if( bStopWhenReached )
	{
		if( bWanderAfterFollow )
		{
			NextState = 'Wandering';
		}
		GotoState( NextState );
	}
	else
	{
		SetTimer( 0.5, true );
	}
}

state Idling
{
	ignores HitWall;
	
		function Used( actor Other, Pawn EventInstigator )
	{
		local PlayerPawn Player;
		foreach allactors(class'PlayerPawn',Player)
		{

				MyBuddy = Player;
				FollowTag = MyBuddy.Tag;
				TriggerFollow();
			break;
		}
	}
	
	function PlayIdlingAnimation()
	{
		PlayAllAnim( IdlingAnim[0],, 0.1, true );
	}

 	function BeginState()
	{
	//	HeadTrackingActor = FindTheNearestActor();
		NotifyMovementStateChange( MS_Waiting, MS_Walking );
		EnableHeadTracking( true );
		EnableEyeTracking( true );
		PlayToWaiting();
		if( Enemy != None )
		{
			GotoState( 'Combatant' );
		}
		bReadyToAttack = true;
	}

	function HearNoise(float Loudness, Actor NoiseMaker)
	{
		local vector OldLastSeenPos;
		
		if( NoiseMaker.IsA( 'LaserMine' ) && !LaserMine( NoiseMaker ).bNPCsIgnoreMe && Loudness == 0.5 && !LineOfSightTo( NoiseMaker ) )
		{
			SuspiciousActor = NoiseMaker;
			GotoState( 'Investigating' );
			return;
		}

		if( bAggressiveToPlayer && NoiseMaker.IsA( 'PlayerPawn' ) || ( bAggressiveToPlayer && NoiseMaker.Instigator.IsA( 'PlayerPawn' ) ) )
		{
			// // log( "HUMANNPC HEARNOISE SETTING ENEMY FOR "$self );
			Enemy = NoiseMaker.Instigator;
			if( Enemy != None )
			{
				GotoState( 'Combatant' );
			}
		}
	}

	function SeePlayer( actor SeenPlayer )
	{
		
	}
			function SeeMonster( actor Seen )
	{
		//FollowTag = '';
		//FollowActor = None;
		HandleSeeMonster( Seen );
	}
Begin:
	WaitForLanding();
	PlayToWaiting();
	if( bShieldUser )
		PlayTopAnim( 'T_ShieldIdle',,0.1, true );

	StopMoving();

}


State() FindingDuke
{

	
}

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
		HeadTrackingActor = None;
	}
		
	function EndState()
	{
		HeadTrackingActor = Enemy;
	}

Begin:
	
	StopMoving();
	WaitForLanding();
	StopFiring();

	SpeechCoordinator.RequestSound( self, 'Pain' );
	AimAdjust = 10000;
	PlayAllAnim(PainAnims[0], 1.0 , 0.1, true );
	FinishAnim();
	PlayToWaiting( 0.12 );
	if(Enemy==None)
		GotoState('FindingDuke');
	else
		GotoState('Combatant');
}
defaultproperties
{
     WalkingAnim=Walk
     WalkingCrouchAnim=crwalk
     RunningAnim=run
     IdlingAnim(0)=Idle
	 PainAnims(0)=pain
	 PainAnims(1)=painr
	 PainAnims(2)=painl
	 PainAnims(3)=painc
     WeaponInfo(0)=(WeaponClass="dnGame.Pistol",PrimaryAmmoCount=999,AltAmmoCount=999)
     //WeaponInfo(1)=(WeaponClass="dnGame.Pistol",PrimaryAmmoCount=999,AltAmmoCount=999)
     bWeaponsActive=True
     Mesh=DukeMesh'c_characters.Bombshell_Quake_Original_MDX'
     DrawScale=1.750000
}
