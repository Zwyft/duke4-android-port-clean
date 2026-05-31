//=============================================================================
// EDFSniper   Edited by _w4s9 EDF Sniper 'gruntified'
// Changelog;
//      8/6/2022  - File Edited
//      9/26/2022 - Added Support for EDFSpeechCoordinator
//=============================================================================
class EDFSniper extends Grunt;

#exec OBJ LOAD FILE=..\Meshes\c_characters.dmx

//Carryover Sniper Variables
var BeamSystem LaserBeam;
var actor DestinationActor;
var vector DestinationActorPos;
var Pawn WatchTarget;
var vector RandOffset;
var float ZOFfset, YOFfset, XOffset;
var float RangeMod;
var vector CurrentRandOffset;
var bool bUp;
var float anAngle;
var bool bTriggerDisabled;
var SniperPoint MyPoint, TestDot2;
var float LaserOffTime;
var float XM, YM, ZM;
var SniperPoint TestDot;
var bool bLaserBeamActive;
//var EDFSpeechCoordinator SpeechCoordinator;

///////////////////////////
//Refactor EnemyNotVisible to hide laser - this prevents it from going thru walls (mostly)
function EnemyNotVisible()
{
	local Name CurrentState;

	DestinationActor.SetLocation(Self.Location);

	if( bRetreatAtStartup )
		return;

	if( TempEnemy != None )
		return;
	CurrentState = GetStateName();

	if( !bContinueFireDisabled && FRand() < 0.23 && ( CurrentState == 'AttackPistol' || CurrentState == 'AttackSniper' ) && TempEnemy == None )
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
			//// // // // // log( Disabling" );
			if( CoverController == None )
			{
				//CoverController = Spawn( class'AICoverController', self );
				if( !bCamping && CurrentCoverSpot.MaxCampTime > 0.0 )
				{
				//	CoverController.MaxCampTime = CurrentCoverSpot.MaxCampTime;
				//CoverController.Target = self;
// SetcallBackTimer( time, true/false, function name )
// EndCallBackTimer()
					// // // // log( SETTING "$self$" to CAMPING" );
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
	{
		 // // log( self$" Going to Hunting 4" );
		GotoState( 'Hunting' );
	}
}
function FireWeapon()
{
	//The Firing sound does not always play or seems too quiet. This is a hack. Needs refactoring W4

	if( Weapon.IsA('SniperRifle') )
	{
		if( Enemy != None )
		{


			Sleep( 1.2 + ( FRand() * 0.1 ) );
				bFire = 1;
				bAltFire = 0;
				if( bShieldUser )
					ShieldShotCount++;
				MakeNoise( 1.0 );
				Weapon.unFire();
				bFire = 0;
				PlaySound( sound'LSniperFire12', SLOT_None, SoundDampening * 0.97);
		}
	}
	Super.FireWeapon();
}
function ChooseAttackState( optional name NextLabel, optional bool bWounded )
{
	//TODO: Close range combat state (pulls out pistol?) Should we let them throw pipebombs?
	local float DistanceFromEnemy;
	local bool bDebugMode;

	// log( "== ChooseAttackState 1 for "$self$" from state "$GetStateName() );
	// // // // // log( == MyCombatController: "$MyCombatController$" "$self );
	// // // // // log( bRetreatAtStartup is "$bRetreatAtStartup );

	if( Enemy == None )
	{
		GotoState( 'Idling' );
		return;
	}

	if( bWounded && MyCombatController != None )
	{
		bWounded = false;
		MyCombatController.EncroachedGrunt( CurrentCoverSpot, self, true );
		//// // broadcastmessage( "ENCROACHED!!!!!!" );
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
			// // // // // log( Sending "$self$" to WaitingForEnemy state" );
			 // // log( self$" Going to WaitingForEnemy state 2" );
			GotoState( 'WaitingForEnemy' );
			return;
		}

		// // // // // log( ChooseAttackState 2 for "$self );
		if( !bCoverOnAcquisition )
		{
			if( !MyCombatController.CheckLastOrderTime( self ) )
			{
				// log( "ChooseAttackstate sending "$self$" to AttackM16 state" );
				GotoState( 'AttackSniper' );
				return;
			}
		}
		if( MyCombatController.CheckLastOrderTime( self ) )
		{
			// // // // // log( ChooseAttackState 3 for "$self$" going to ControlledCombat state." );
			 // // // // log( Going to controlledcombat 1 for "$self );

			GotoState( 'ControlledCombat' );
			return;
		}
	}

	DistanceFromEnemy = VSize( Location - Enemy.Location );

//	if( InitialCoverTag != '' && bUseInitialCoverTag )
//	{
		//// // // // // log( Going to NewCover 2" );
//		// // // // // log( ChooseAttackState 4 for "$self );
//		GotoState( 'NewCover' );
//		return;
//	}
	if( bCoverOnAcquisition && !bKneelAtStartup )
	{
	//	bCoverOnAcquisition = false;
		// // // // // log( ChooseAttackState 5 for "$self );
		// log( self$" 5 CHOOSEATTACK STATE CALLED FROM STATE "$GetStateName() );
		// log( self$" bCoverOnAcquisition was "$bCoverOnAcquisition );

		if( MyCombatController != None )
		{
			// // // // // log( ChooseAttackState 6 for "$self$" going to ControlledCombat state" );
			 // // log( Going to controlledcombat 2 for "$self );
			GotoState( 'ControlledCombat' );
			return;
		}
		else
		{
		// log( self$" 6 CHOOSEATTACK STATE CALLED FROM STATE "$GetStateName() );

			//// // // // // log( Going to NewCover 3" );
			// // // // // log( ChooseAttackState 7 for "$self$" going to newCover state"  );
			GotoState( 'NewCover' );
			return;
		}
	}
	// // // // // log( ChooseAttackState 8 for "$self );
	// log( self$" 7 CHOOSEATTACK STATE CALLED FROM STATE "$GetStateName() );

	// FIXME
	if( DistanceFromEnemy <= 256 )
	{
		log(" CHOOSE MELEE ATTACK STATE " );
		GotoState( 'Retreat' );
	}

	if( Weapon.IsA( 'm16' ) )
	{
	// log( self$" 8 CHOOSEATTACK STATE CALLED FROM STATE "$GetStateName() );

		// // // // // log( ChooseAttackState 9 for "$self );
		if( GetPostureState() == PS_Crouching )
			NextLabel = 'AfterFire';

		// log( "ChooseAttackState 10 Going to AttackM16 state for "$self );
		GotoState( 'AttackM16', NextLabel );
	}

	else if( Weapon.IsA( 'Pistol' ) )
	{
		// log( self$" 9 CHOOSEATTACK STATE CALLED FROM STATE "$GetStateName() );
		// // // // log( "NEXTLABEL: "$NextLabel );
		// // // // // log( Going to pistol attack state." );
		if( GetPostureState() == PS_Crouching )
			NextLabel = 'AfterFire';

		// // // // log( "GOING TO ATTACK PISTOL NEXT LABEL IS "$Nextlabel );
		if( !bShieldUser )
			GotoState( 'AttackPistol', NextLabel );
		else
			GotoState( 'ShieldAttackPistol', NextLabel );
	}

	else if( Weapon.IsA( 'Shotgun' ) )
	{
		// // // // // log( ChooseAttackState 11 for "$self );
		GotoState( 'AttackShotgun', NextLabel );
	}
	else if(Weapon.IsA('SniperRifle'))
	{
		if(bSniper)
		{
			MakeLaserBeam();
		}

		GotoState( 'AttackSniper', NextLabel );
	}
		// log( self$" 10 CHOOSEATTACK STATE CALLED FROM STATE "$GetStateName() );

	NextLabel = '';
	// // // log( self$" ChooseAttack state end function" );
}

//Removed a lot of commented code. removed performance hog TestDot. Laser Enemy will ALWAYS be Enemy. - Not like 3DRs vision (panning laser across an area and if you collide with it, they shoot?)
function MakeLaserBeam()
{
	local vector HitLocation, HitNormal, EndPos;
	local actor HitActor;
	local vector ZAdjust;
	local float f, Dist;
	local MeshInstance Minst;
	local int Bone;

	
	Minst = WatchTarget.GetMeshInstance();
	Bone = Minst.BoneFindNamed( 'Head' );
	DesiredRotation = rotator( ( vect( 0, 0, 1 ) * -32 )+ Minst.MeshToWorldLocation( Minst.BoneGetTranslate( Bone, true, false ) ) - Location );

	if( FRand() < 0.33 )
	{

	}

	if( WatchTarget != None )
	{
		ZAdjust = ( WatchTarget.Location - Location );
		ZAdjust.X = 0;
		ZAdjust.Y = 0;
	}

	HitActor = Trace( HitLocation, HitNormal, Location /*+ ( BaseEyeHeight * vect( 0, 0, 1 ) )*/ + Vector( ViewRotation ) * 10000, Location, false);

	if( HitActor == None )
		HitActor = Trace( HitLocation, HitNormal, Enemy.Location , Location, false );

	if( DestinationActor == None )	
	{
		DestinationActor = Spawn( class'SniperPoint', self,, Enemy.Location ); //+ ZAdjust ); // + ( RandOffset * 10 ) );
		DestinationActor.SetCollision( false, false, false );
	}
	else {
//				Weapon.Mesh = dukemesh'w_snipergun';
//			Minst = Weapon.GetMeshInstance();
//			bone = Minst.BoneFindNamed( 'MuzzleMount' );
			
			if( bone != 0 )
			{
				HitActor = Trace( HitLocation, HitNormal, Minst.MeshToWorldLocation( Minst.BoneGetTranslate( bone, true, false ) ) + vector( Minst.MeshToWorldRotation( Minst.BoneGetRotate( bone ) ) ) * 10000, Minst.MeshToWorldLocation( Minst.BoneGetTranslate( bone, true, false ) ), true );
				//broadcastmessage( "HITACTOR: "$HiTActor );
//				DestinationActor.SetLocation( Minst.MeshToWorldLocation( Minst.BoneGetTranslate( bone, true, false ) ) + vector( Minst.MeshToWorldRotation( Minst.BoneGetRotate( bone ) ) ) * 10000  );
				//DestinationActor.SetLocation( TestDot.Location + vector( TestDot.Rotation ) * 10000 );
//				DestinationActor.SetLocation( Weapon.Location + vector( ViewRotation ) * 10000 );
			}
				//	TestDot.Location + Vector( TestDot.Rotation ) * 10000 );
		//	else
		//	DestinationActor.SetLocation( HitLocation );
		//	MyPoint.SetLocation( DestinationActor.Location );
		//	MyPoint.SetRotation( rotator( HitNormal ) );
		//	MyPoint.SetLocation( DestinationActor.Location );
		//	MyPoint.SetRotation( rotator( HitNormal ) );
	}

//	if( HitActor == WatchTarget )
//	{
//		bTriggerDisabled = true;
//		//bROADCASTMESSAGE( "sniping" );
//		GotoState( 'Sniping', 'Fire' );
//		return;
//	}		

	//DesiredRotation = rotation + rotator( RandOffset * 5 );
	anAngle += 1.0484;

//	if( HitActor == WatchTarget )
//	{
//		log( "Going!" );
//		GotoState( 'Sniping', 'Fire' );
//		return;
//	}

	//RandOffset *= 0.98;

	if (LaserBeam == none)
	{
/*		LaserBeam = spawn(class'BeamSystem',Self,, Location + ( BaseEyeHeight * vect( 0, 0, 1 ) ) );
		TestDot = spawn( class'SniperPoint', Weapon );
		TestDot.AttachActorToParent( Weapon,true, true );
		TestDot.MountType = MOUNT_MeshBone;
		TestDot.MountMeshItem = 'MuzzleMount';
		TestDot.SetPhysics( PHYS_MovingBrush );
		TestDot.MountOrigin.Z = 6;
*/
		LaserBeam = spawn(class'BeamSystem',Self,, Location + ( BaseEyeHeight * vect( 0, 0, 1 ) ) );
		LaserBeam.SetOwner( Weapon );
		LaserBeam.AttachActorToParent( Weapon, true, true );
		LaserBeam.MountMeshItem = 'MuzzleMount';
		LaserBeam.MountType = MOUNT_MeshSurface;
		LaserBeam.SetPhysics( PHYS_MovingBrush );
		LaserBeam.MountOrigin.X = -33;
		LaserBeam.MountOrigin.Z = 9;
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
		LaserBeam.Enabled = true;
        LaserBeam.TriggerType = BSTT_None;
        LaserBeam.BeamBrokenWhen = BBW_Never;
        LaserBeam.BeamBrokenAction = BBA_TriggerOwner;
        LaserBeam.NumberDestinations = 1;
        LaserBeam.DestinationActor[0] =DestinationActor;
		LaserBeam.DestinationOffset[0] = vect( 0, 0, 0 );
		LaserBeam.RemoteRole = ROLE_None;
		LaserBeam.BeamBrokenWhenClass = class'Trigger';
        LaserBeam.BeamBrokenIgnoreWorld = false;
		LaserBeam.VisibilityRadius=30000;
		LaserBeam.bUseViewPortForZ = false;
		LaserBeam.bIgnoreBList = true;
		bLaserBeamActive = true;

	}

}

function Died( pawn Killer, class<DamageType> DamageType, vector HitLocation, optional vector Momentum )
{
	if( LaserBeam != None )
		LaserBeam.Destroy();
		LaserBeam = none;
	if( DestinationActor != None )
		DestinationActor.Destroy();

	Super.Died( Killer, DamageType, HitLocation );
}

//3DR State sniping removed - Didn't work well enough sad. Now uses base Grunt states.

state AttackSniper extends Attack
{
	//ignores SeePlayer;

	function SeePlayer( actor Seen )
	{
		if( TempEnemy != None )
		{
			if( Enemy.IsA( 'AITempTarget' ) )
				Enemy.Destroy();

			// log( self$" SETTING ENEMY E" );
			Enemy = Seen;
			Target = Seen;
			TempEnemy = None;
			Disable( 'SeePlayer' );
			Enable( 'EnemyNotVisible' );
		}
		Super.SeePlayer( Seen );
	}

	function BeginState()
	{
		// // // // // log( AttackM16 BeginState. Enemy is "$Enemy );
	}

	function EndState()
	{
		if( FireController != None )
			FireController.Destroy();
	}

	function Tick( float DeltaTime )
	{
		local float DistanceFromEnemy;
		if(bSniper)
		DestinationActor.SetLocation(Enemy.Location);
		Super.Tick( DeltaTime );
	}

StandUp:
	// log( "StandUp label for "$self );
	if( GetPostureState() == PS_Crouching && !bKneelAtStartup )
	{
		bIntoCrouch = true;
		PlayToStanding();
		FinishAnim( 2 );
		PlayBottomAnim( 'None' );
		bIntoCrouch = false;
		SetPostureState( PS_Standing );
		PlayToWaiting( 0.35 );
			// // // // log( "PLAY WEAPON IDLE 11" );
		PlayWeaponIdle();
		Sleep( 0.15 );
	}
	// // // log( self$" ChooseAttackState From AttackM16 state 1" );
	ChooseAttackState();

DoneTurn:
	// // log( ### PLAYBOTTOM ANIM NONE 2" );
	// log( "DoneTurn label for "$self );
	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );
	bIsTurning = false;
Begin:
	SpeechCoordinator.RequestSound( self, 'RangedAttack' );
	// log( "Begin label for "$self );

	if( FRand() < 0.25 && !bSteelSkin && bCanSayAttackPhrase )
	{
	// log( "1 Begin label for "$self );

		SpeechCoordinator.RequestSound( self, 'RangedAttack' );
		bCanSayAttackPhrase = false;
		SetCallBackTimer( 2.0, false, 'EnableAttackPhrase' );
	}
	if( !MustTurn() )
	{
	// log( "2 Begin label for "$self );

		PlayToWaiting( 0.12 );
		PlayWeaponIdle();
	}

	if( TempEnemy == None )
		Disable( 'SeePlayer' );
	else
		Enable( 'SeePlayer' );
		// log( "3 Begin label for "$self$" HeadTrackingActor is: "$HeadTrackingActor );

	PlayWeaponIdle();
	if( TempEnemy == None )
		Enable( 'EnemyNotVisible' );
	if( !IsAnimating( 0 ) )
		PlayToWaiting( 0.12 );
	Enable( 'AnimEnd' );
	RotationRate.Yaw = 36000;
	HeadTrackingActor = Enemy;
	DesiredRotation = rotator( HeadTrackingActor.Location - Location );
	dnWeapon( Weapon ).FireAnim.AnimSeq = '';
	// log( "4 Begin label for "$self );

Turning:
	// // // log( self$" Disable SeePlayer 12 for "$self );
	// log( "TURNING label for "$self );
	if( TempEnemy == None )
	{
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );
	}
	else
		Enable( 'SeePlayer' );
	// log( "1 Turn label for "$self );

	if( !IsAnimating( 1 ) )
	{
//		StopFiring();
			// // // // log( "PLAY WEAPON IDLE 13" );
//		PlayWeaponIdle( 0.12 );
		Sleep( 1.0 );
	// log( "21 Turn label for "$self );

	}
	if( MustTurn( Enemy ) )
	{
	// log( "3 Turn label for "$self );

		//Sleep( 0.2 * FRand() );
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Begin' );
	}
		// log( "4 Turn label for "$self );

	bReadyToAttack = true;

Firing:
	// log( "Firing 1 for "$self$" Enemy is "$Enemy );
	// // // log( self$" Disable SeePlayer 14 for "$self );
	
	if( SafeToCrouch() && GetPostureState() != PS_Crouching && !MustTurn( Enemy ) && !bCrouchShiftingDisabled && FRand() < 0.6 )
	{
	// log( "Firing 2 for "$self );
		TransitionCrouch();
	}
	else if( !bKneelAtStartup && !bCrouchShiftingDisabled && GetPostureState() == PS_Crouching )
	{
	// log( "Firing 3 for "$self );
		Goto( 'StandUp' );
	}
	else
	if( !bDodgeSidestepDisabled && FRand() < 0.25 && GetPostureState() != PS_Crouching && !MustTurn( Enemy ) ) //&& VSize( Location - Enemy.Location ) > 256 )

	{
	// log( "Firing 4 for "$self );
		// // log( GOING TO DODGEROLL 3" );
		SetDodgeDisabled();
		GotoState( 'DodgeSideStep' );
	}

	if( TempEnemy == None )
	{
	// log( "Firing 5 for "$self );
		Disable( 'SeePlayer' );
		Enable( 'EnemyNotVisible' );

	}
	else
		Enable( 'SeePlayer' );

	//Sleep( 0.11 );
	if( Weapon.GottaReload() )
	{
		//// // // // // log( Weapon GottaReload!" );
		// Necessary or not?
	// log( "Firing 6 for "$self );
		if( CurrentCoverSpot == None && MyCombatController.CheckLastOrderTime( self ) )
		{
			 // // // // log( Going to controlledcombat 4 for "$self );
			GotoState( 'ControlledCombat' );
		}
		else
		{
			NextState = GetStateName();
			NextLabel = 'AfterFire';
			GotoState( 'Reloading' );
		}
	}
		// log( "Firing 7 for "$self );
	dnWeapon( Weapon ).FireAnim.AnimTween = 0.1;
	PlayRangedAttack();
	bFire = 0;
		// log( "Firing 8 for "$self );
	if( FRand() < 0.25 )
		Sleep( 0.65 );
	else
		Sleep( 0.13 );
	NextLabel = 'AfterFire';

AfterFire:
	// // // log( self$" Attack pistol AfterFire label for "$self );
	// log( self$" AttackPistol begin Label 7" );
	// log( "Firing 11 for "$self );
	// Handle crouching.
	PlayToWaiting( 0.12 );

	if( GetPostureState() != PS_Crouching && VSize( Enemy.Location - Location ) < 72 )
		ChooseMeleeAttackState();
	// log( "Firing 12 for "$self );
	if( FRand() < 0.23 && VSize( Location - Enemy.Location ) < 256 && GetPostureState() != PS_Crouching && CanRetreat())
	{
		GotoState( 'Retreat' );
	}
	else
	if( MyCombatController != None )
	{
		if( FRand() < 0.75 && MyCombatController.CheckLastOrderTime( self ) )
		{
			// // log( self$" == Going to ControlledCombat state from AttackPistol state." );
			 // // // // log( Going to controlledcombat 3 for "$self );
			GotoState( 'ControlledCombat' );
		}
		else
		{
			//Sleep( 0.12 );
			Goto( 'Begin' );
		}
	}

	// Handle standing back up if necessary, else continue fire loop.
	if( GetPostureState() == PS_Crouching )
	{
		if( !MustTurn( Enemy ) )
			Goto( 'Firing' );
		else
			Goto( 'StandUp' );
	}

	Goto( 'Begin' );
}

//Adjust Aim for accuracy otherwise the sniper misses too much. NEEDS BALANCING.
function rotator AdjustAim(float projSpeed, vector projStart, int aimerror, bool leadTarget, bool warnTarget)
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

//	// // // log( "AIMERROR: "$AimError );
	AimError = 180;
	// // // // log( "Target: "$Target );
	// // // // log( "Enemy : "$Enemy );


	if ( Target == None || Target != Enemy )
		Target = Enemy;
	if ( Target == None )
	{
		bFire = 0;
		bAltFire = 0;
		return Rotation;
	}

	if ( !Target.bIsPawn )
		return rotator(Target.Location - projstart);

	FireSpot = Target.Location;
	TargetDist = VSize(Target.Location - Location);
	Accuracy = 0;
	if( TargetDist > 350 )
	{
		if( TargetDist < 624 )
			AccuracyMod = 14.0;
		else
			AccuracyMod = 15;
	}
	else
		AccuracyMod = 13.5;

	aimerror = aimerror * (AccuracyMod - 10 *
		((Target.Location - Location)/( TargetDist ) /* + ( TargetDist * 0.75 ) )*/
			Dot Normal((Target.Location + 1.25 * Target.Velocity) - (Location + Velocity))));
	if ( ((projSpeed == 0) || (Projspeed >= 1000000)) )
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
			aimerror = aimerror * (2.4 - 0.2 * (0.1 + FRand())); // here
		if ( (Level.TimeSeconds - LastPainTime < 0.2) || (Physics == PHYS_Falling) || (Target.Physics == PHYS_Falling) )
			aimerror *= 1.5;
	}
	else
		aimerror = aimerror * (1.7 - 0.4 * (0.1 + FRand())); // here

	if ( !leadTarget || (accuracy < 0) )
		aimerror -= aimerror * accuracy;

	if (leadTarget && (projSpeed > 0))
	{
		TargetVel = Target.Velocity;
		if ( Target.Physics == PHYS_Falling )
		{
			if ( Target.Region.Zone.ZoneGravity == Target.Region.Zone.Default.ZoneGravity )
				TargetVel.Z = FMin(-160, TargetVel.Z);
			else
				TargetVel.Z = FMin(0, TargetVel.Z);
		}
		FireSpot += FMin(1, 0.7 + 0.6 * FRand()) * TargetVel * TargetDist/projSpeed;
		FireSpot.Z = FMin(Target.Location.Z, FireSpot.Z);
		if ( (Target.Physics != PHYS_Falling) && (FRand() < 0.55) && (VSize(FireSpot - ProjStart) > 1000) )
		{
			TargetLook = Target.Rotation;
			if ( Target.Physics == PHYS_Walking )
				TargetLook.Pitch = 0;
			if ( ((Vector(TargetLook) Dot Normal(Target.Velocity)) < 0.71) )
				bClean = false;
			else
				bClean = FastTrace(FireSpot, ProjStart);
		}
		else
			bClean = FastTrace(FireSpot, ProjStart);
		if ( !bClean)
		{
			if ( FRand() < 0.3 )
				FireSpot = Target.Location;
			else
				FireSpot = 0.5 * (FireSpot + Target.Location);
		}
	}

	bClean = false; //so will fail first check unless shooting at feet
	if ( Target.bIsPawn && (!bNovice || bDefendMelee)
		&& (Weapon != None)
		&& (Weapon.bRecommendSplashDamage || (Weapon.bRecommendAltSplashDamage && (bAltFire != 0)))
		&& (((Target.Physics == PHYS_Falling) && (Location.Z + 80 >= Target.Location.Z))
			|| ((Location.Z + 19 >= Target.Location.Z) && (bDefendMelee || (skill > 2.5 * FRand() - 0.5)))) )
	{
	 	HitActor = Trace(HitLocation, HitNormal, FireSpot - vect(0,0,1) * (Target.CollisionHeight + 6), FireSpot, false);
 		bClean = (HitActor == None);
		if ( !bClean )
		{
			FireSpot = HitLocation + vect(0,0,3);
			bClean = FastTrace(FireSpot, ProjStart);
		}
		else if ( Target.Physics == PHYS_Falling )
			bClean = FastTrace(FireSpot, ProjStart);
		else
			bClean = false;
	}
	if ( !bClean )
	{
		//try middle
		FireSpot.Z = Target.Location.Z;
 		bClean = FastTrace(FireSpot, ProjStart);
	}
	if( !bClean )
	{
		////try head
 		FireSpot.Z = Target.Location.Z + 0.9 * Target.CollisionHeight;
 		bClean = FastTrace(FireSpot, ProjStart);
	}
	if ( !bClean && (Target == Enemy) )
	{
		FireSpot = LastSeenPos;
		if ( Location.Z >= LastSeenPos.Z )
			FireSpot.Z -= 0.7 * Enemy.CollisionHeight;
	 	HitActor = Trace(HitLocation, HitNormal, FireSpot, ProjStart, false);
		if ( HitActor != None )
		{
			FireSpot = LastSeenPos + 2 * Enemy.CollisionHeight * HitNormal;
			if ( Weapon.bSplashDamage && !bNovice )
			{
			 	HitActor = Trace(HitLocation, HitNormal, FireSpot, ProjStart, false);
				if ( HitActor != None )
					FireSpot += 2 * Enemy.CollisionHeight * HitNormal;
			}
//			if ( Weapon.RefireRate < 0.99 )
				bFire = 0;
//			if ( Weapon.AltRefireRate < 0.99 )
				bAltFire = 0;
			SetTimer(TimeBetweenAttacks, false);
		}
	}

	FireRotation = Rotator(FireSpot - ProjStart);
	realYaw = FireRotation.Yaw;
	aimerror = Rand(2 * aimerror) - aimerror;
	FireRotation.Yaw = (FireRotation.Yaw + aimerror) & 65535;

	if ( (Abs(FireRotation.Yaw - (Rotation.Yaw & 65535)) > 8192)
		&& (Abs(FireRotation.Yaw - (Rotation.Yaw & 65535)) < 57343) )
	{
		if ( (FireRotation.Yaw > Rotation.Yaw + 32768) ||
			((FireRotation.Yaw < Rotation.Yaw) && (FireRotation.Yaw > Rotation.Yaw - 32768)) )
			FireRotation.Yaw = Rotation.Yaw - 8192;
		else
			FireRotation.Yaw = Rotation.Yaw + 8192;
	}
	FireDir = vector(FireRotation);
	// avoid shooting into wall
	FireDist = FMin(VSize(FireSpot-ProjStart), 400);
	FireSpot = ProjStart + FireDist * FireDir;
	HitActor = Trace(HitLocation, HitNormal, FireSpot, ProjStart, false);

	if ( HitActor != None )
	{
		if ( HitNormal.Z < 0.7 )
		{
			FireRotation.Yaw = (realYaw - aimerror) & 65535;
			if ( (Abs(FireRotation.Yaw - (Rotation.Yaw & 65535)) > 8192)
				&& (Abs(FireRotation.Yaw - (Rotation.Yaw & 65535)) < 57343) )
			{
				if ( (FireRotation.Yaw > Rotation.Yaw + 32768) ||
					((FireRotation.Yaw < Rotation.Yaw) && (FireRotation.Yaw > Rotation.Yaw - 32768)) )
					FireRotation.Yaw = Rotation.Yaw - 8192;
				else
					FireRotation.Yaw = Rotation.Yaw + 8192;
			}
			FireDir = vector(FireRotation);
			FireSpot = ProjStart + FireDist * FireDir;
			HitActor = Trace(HitLocation, HitNormal, FireSpot, ProjStart, false);
		}
		if ( HitActor != None )
		{
			FireSpot += HitNormal * 2 * Target.CollisionHeight;
			if ( !bNovice )
			{
				HitActor = Trace(HitLocation, HitNormal, FireSpot, ProjStart, false);
				if ( HitActor != None )
					FireSpot += Target.CollisionHeight * HitNormal;
			}
			FireDir = Normal(FireSpot - ProjStart);
			FireRotation = rotator(FireDir);
		}
	}

	if ( warnTarget && (Pawn(Target) != None) )
		Pawn(Target).WarnTarget(self, projSpeed, FireDir);

	//viewRotation = FireRotation;
	return FireRotation;
}

function PlayWeaponIdle( optional float TweenTime )
{
		if( Weapon.IsA( 'SniperRifle' ) )
		{
		PlayTopAnim( 'T_M16Idle',, TweenTime, true );
		return;
		}
		else
	Super.PlayWeaponIdle();
}

function PlayWeaponFire( optional float TweenTime )
{
	if( Weapon.IsA( 'SniperRifle' ) )
	{
		PlayTopAnim( 'T_M16Fire',, TweenTime, false, false, false );
		return;
		}
	Super.PlayWeaponFire();
}

//Adjusted Grunt State 
state Retreat 
{
	ignores SeePlayer;

	function HitWall( vector HitNormal, Actor HitWall )
	{
		StopMoving();
		PlayToWaiting( 0.12 );
		ChooseAttackState();
	}

	function Bump( actor Other )
	{
		log( self$" === RETREAT BUMP" );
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
		// // // log( self$"ANIMENDEX: "$GetSequence( Channel ) );
		if( Channel == 1 && GetSequence( 0 ) != 'A_RollRightA' )
		{
						// // // // log( "PLAY WEAPON IDLE 26" );
			PlayWeaponIdle();
		}
	}

	function EndState()
	{
		// // // // // log( SETTING AUTO FIRE OFF" );
		EndCallBackTimer( 'EnemyDistanceCheck' );
		SetAutoFireOff();
		MinHitWall = Default.MinHitWall;
	}

	function SetPlayerEnemy()
	{
		local PlayerPawn P;
		foreach allactors( class'PlayerPawn', P )
		{
			// log( self$" SETTING ENEMY L" );

			Enemy = P;
			break;
		}
	}

	function Tick( float DeltaTime )
	{
		local rotator Yaw1, Yaw2;

		if( GetSequence( 0 ) == 'B_BackPedaling' && MustTurn( Enemy ) )
		{
			StopMoving();
			PlayToWaiting();
			if( VSize( Location - Enemy.Location ) < 300 )
				GotoState( 'Retreat', 'Begin' );
			else
				ChooseAttackState();
		}
		/*
		else
		if( bIsTurning )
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

//	function AnimEndEx( int Channel )
//	{
//		if( Channel == 1 ) 
//			PlayWeaponIdle();
//	}

	function EnemyDistanceCheck()
	{
		if( VSize( Enemy.Location - Location ) < 135 )
		{
			bRetreatAtStartup = false;
			bRotateToEnemy = false;
			EndCallBackTimer( 'EnemyDistanceCheck' );
			SetAutoFireOff();
			// // // // // log( Going to Idling 1" );
			GotoState( 'Idling' );
		}
	}

			
	function BeginState()
	{
		Enable( 'EnemyNotvisible' );
		HeadTrackingActor = Enemy;
		MinHitWall = 400;
		if( bRetreatAtStartup )
		{
			SetCallBackTimer( 0.15, true, 'EnemyDistanceCheck' );
		}
			// SetcallBackTimer( time, true/false, function name )
// EndCallBackTimer()
		//	if( RetreatTimer > 0.0 )
	//	{
			//SetCallBackTimer( RetreatTimer, false, 'BreakRetreat' );
	//	}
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
	
//		GetAxes( rotator( normal(  Enemy.Location - Location ) ), X, Y, Z );

		CheckPoint = ( Location + ( -24 * X ) );
		
	//	HitActor = Trace( HitLocation, HitNormal, Location + ( -64 * X ), Location, true );
		
	//	if( HitActor != None )
	//	{
	//		MoveTimer = -1.0;
	//		PlayToWaiting( 0.12 );
	//		ChooseAttackState();
	//		return vect( 0, 0, 0 );
	//	}

		if( PointReachable( CheckPoint ) && CanSeeEnemyFrom( CheckPoint ) )
		{
			return CheckPoint;
		}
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

		log( "SetRetreatPoint 1 for "$self );
		GetAxes( Rotation, X,Y,Z );
		log( "SetRetreatPoint 2 for "$self );
		VectorList[ 0 ] = Location + ( ( CollisionRadius ) * Y );
		VectorList[ 1 ] = Location - ( ( CollisionRadius ) * Y );
		VectorList[ 2 ] = Location + ( ( CollisionHeight ) * Z );
		VectorList[ 3 ] = Location - ( ( CollisionHeight ) * Z );

		for( C = 0; C <= 3; C++ )
		{
			HitActor = Trace( HitLocation, HitNormal, VectorList[ C ] + ( -72 * X ), VectorList[ C ], true );
			if( HitActor != None )
			{
		log( "SetRetreatPoint 3 for "$self );
				StopMoving();
				PlayToWaiting( 0.12 );
				//ChooseAttackState();
				return false;
			}
		}
	
//		GetAxes( rotator( normal(  Enemy.Location - Location ) ), X, Y, Z );

		CheckPoint = ( Location + ( -24 * X ) );

	//	HitActor = Trace( HitLocation, HitNormal, Location + ( -64 * X ), Location, true );
		
	//	if( HitActor != None )
	//	{
	//		MoveTimer = -1.0;
	//		PlayToWaiting( 0.12 );
	//		ChooseAttackState();
	//		return vect( 0, 0, 0 );
	//	}

		if( PointReachable( CheckPoint ) && CanSeeEnemyFrom( CheckPoint ) )
		{
		log( "SetRetreatPoint 4 for "$self );
		log(" New Destination: "$CheckPoint );
		log( "Enemy Location: "$Enemy.Location );
			RetreatLocation = CheckPoint;
			return true;
		}
	}
Reload:
	if( RegularWeapon() )
	{
		Disable( 'AnimEnd' );
		StopFiring();
		PlayTopAnim(dnWeapon(Weapon).ReloadStartAnim.AnimSeq,,0.1);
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
	log( self$" Retreat DoneTurn Label" );
	PlayBottomAnim( 'None' );
	PlayAllAnim( 'A_IdleStandActive',, 0.1, true );
	bIsTurning = false;

Begin:
	log( self$" Retreat begin label 1" );
	Enable( 'AnimEnd' );
	if( GetPostureState() == PS_Crouching )
	{
	log( self$" Retreat begin label 2" );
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
		log( self$" Retreat begin label 3" );
	if( !IsAnimating( 0 ) )
		PlayToWaiting( 0.12 );
	log( self$" Retreat begin label 4" );
	Enable( 'AnimEnd' );
	RotationRate.Yaw = 40000;
	DesiredRotation = rotator( Enemy.Location - Location );
	dnWeapon( Weapon ).FireAnim.AnimSeq = '';
	log( self$" Retreat begin label 5" );
Turning:
	log( self$" Retreat begin label 6" );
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
	log( self$" Retreat begin label 7" );
BeginRetreat:
	//FireController = Spawn( class'AIFireController', self );
	//FireController.Target = self;
	if( bFire == 0 )
		SetAutoFireOn();
	//// // // // // log( FIRECONTROLLER: "$FireController );
PostBegin:
	//dnWeapon( Weapon ).FireAnim.AnimTween = 0.24;
	//PlayTopAnim( 'T_M16Fire',, 0.1, false, false, true );
	//PlayRangedAttack();
	//PlayOwnedSound(sound'dnsWeapn.m16.GunFire053', SLOT_Interface, SoundDampening*0.4 );
	//Weapon.ClientSideEffects( false );
	//Sleep( 0.1 + ( FRand() * 0.1 ) );
	//bRotateToEnemy = true;
	if( bRetreatAtStartup )
	{
		Goto( 'RetreatToPoint' );
	}
		log( self$" Retreat begin label 8" );
	//estination = GetRetreatPoint();
	if( !SetRetreatPoint() )
	//if( Destination == vect( 0, 0, 0 ) || ( VSize( Destination - Enemy.Location ) < VSize( Location - Enemy.Location ) ) )
	{
	log( self$" Retreat begin label 9" );
		FinishAnim( 2 );
		PlayToWaiting( 0.12 );
		StopMoving();
		ChooseAttackState();
	}
	else
	{
	log( self$" Retreat begin label 10" );
		//Sleep( 1.0 );
		//TurnTo( Enemy.Location );
		//Goto( 'PostBegin' );

	if( GetSequence( 2 ) != 'B_BackPedaling' ) 
		{
			PlayBottomAnim( 'B_BackPedaling',, 0.12, true );
		}
	//	StrafeTo( RetreatLocation, Enemy.Location, 0.16 );
		RotationRate.Yaw = 0;
		MoveTo( RetreatLocation, 0.16 );
		RotationRate.Yaw = Default.RotationRate.Yaw;

//		TurnTo( Enemy.Location );
		log( self$" Retreat begin label 11" );
		if( VSize( Location - Enemy.Location ) > 300 )
		{
		log( self$" Retreat begin label 12" );

			if( GetSequence( 0 ) == 'B_BackPedaling' ) 
			{
		log( self$" Retreat begin label 13" );

				FinishAnim( 0 );
				PlayToWaiting( 0.12 );
			}
		log( self$" Retreat begin label 14" );

			FireController.Destroy();
			log( self$"ChooseAttackState From retreat 3" );
			ChooseAttackState();
		}
		else
		{
					log( self$" Retreat begin label 15" );

			Goto( 'PostBegin' );
		}
	}

RetreatToPoint:
	//SetPlayerEnemy();
	RetreatDestination = FindActorTagged(class'Actor',RetreatTag);
	// // // log( self$" RETREAT DESTINATION IS "$RetreatDestination );
	
	if( !FindBestPathToward( RetreatDestination, true ) )
	{
		// // // // // log( Forced retreat failed." );
		// // // // // log( Going to Idling 2" );
		GotoState( 'Idling' );
	}
	else
	{
		// // // log( self$" Found best path toward "$RetreatDestination );

		if( GetSequence( 2 ) != 'B_BackPedaling' ) 
		{
			PlayBottomAnim( 'B_BackPedaling',, 0.12, true );
		}
		bRotateToEnemy = true;
		//StrafeTo( Destination, Enemy.Location, 0.16 );
		MoveToward( MoveTarget, 1.00 );
		bRotateToEnemy = false;
		if( VSize( Location - RetreatDestination.Location ) > 48 )
			Goto( 'RetreatToPoint' );
		else
		{
			bRetreatAtStartup = false;
			// // // // // log( Going to Idling 3" );
			GotoState( 'Idling' );
		}
	}
}

DefaultProperties
{
     bIdleChatter=True
     myVoiceType=VoiceSniper
     AggressionDistance=2048.000000
     WeaponInfo(0)=(WeaponClass="dnGame.SniperRifle",PrimaryAmmoCount=500,AltAmmoCount=50)
     WeaponInfo(1)=(WeaponClass="dnGame.Pistol",PrimaryAmmoCount=500,AltAmmoCount=50)
     bVisiblySnatched=True
     bSnatched=True
     SightRadius=30000.000000
     PeripheralVision=-1.000000
     bNoRotConstraint=True
     EgoKillValue=8
     bIsHuman=True
     GroundSpeed=420.000000
     SoundDampening=256.000000
     BaseEyeHeight=27.000000
     EyeHeight=27.000000
     VisibilityRadius=8000.000000
     Health=50
     CollisionRadius=17.000000
     CollisionHeight=39.000000
     RotationRate=(Pitch=36384,Yaw=36384,Roll=36384)
     Mesh=DukeMesh'c_characters.EDF_sniper'
     SoundRadius=0
     SoundVolume=0
     TransientSoundVolume=256.000000
}
