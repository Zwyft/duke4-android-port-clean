//=============================================================================
// TeslaRaptor
//
// Changelog;
//		Futuretime23 - 10/25/2022 
//			Added file
//		LiquidOtacon - 2/18/2023
//			Set bNoCollisionFail to True
//=============================================================================
class TeslaRaptor extends Creature;

#exec OBJ LOAD FILE=..\meshes\modpack.dmx
#exec OBJ LOAD FILE=..\sounds\a_ambient.dfx
#exec OBJ LOAD FILE=..\sounds\a_impact.dfx

/*================================================================
	Sequences:
	
	BlastA
	BurrowDn
	BurrowIdle
	BurrowUp
	DeathA
	DeathB
	DeathC
	IdleA
	IdleB
	JumpAttckShortir
	JumpSlashLand
	JumpSlashStart
	PainA
	PainB
	PainC
	RunB
	AttckShort
	AttckShort
	TurnL35
	TurnR35
	Walk
================================================================*/
var class<DamageType> TempDam;
var vector TempMomentum, TempHitLocation;

var() bool		bBurrowAmbush			?( "Have creature burrowing at start for an ambush." );
var() float		AmbushRadius			?( "Distance enemy must be before rising for ambush." );
var() float		CheckAmbushFrequency	?( "How often to check the AmbushRadius for a player enemy." );

var byte	MoveDir;
var bool	bCanBurrow;
var bool	bCanPlayPain;
var bool	bWaitForEnemyMove;
var vector	LastEnemyLocation;
var SnatcherRubble MyMound;
var byte	RunMode;
var bool	bRunShiftDisabled;
var class<Material> CurrentMaterial;

// Old obsolete vars COPIED FROM TERMINATOR FUCKER NEED TO CLEAN UP
var BeamSystem			LaserBeam1, LaserBeam2;
var actor				LaserDestination1, LaserDestination2;
var bool				bShocking;
var() float				ShockTime;
var float				CurrentShockTime;
var actor				ShockedTarget;
var bool				bPlayerStunned;
var float				CurrentStunTime;
var float				MaxStunTime;
var float				MaxEyeBeamTime;
var float				CurrentEyeBeamTime;
var RobotEye			Dot1, Dot2;
var StunLeech			MyStunLeech;
var() bool				bFirstAttackPound;
var bool				bEyelessLeft, bEyelessRight;
var dnRobotShockFX_Spawner1		MySpawnerA, MySpawnerB, MySpawnerC;
var dnRobotShockFX_SparkBeamA	MyBeamA, MyBeamB;




function PostBeginPlay()
{
	RotationRate.Pitch = 0;
	bCanBurrow =	 false;
	bCanPlayPain =	 true;
	RotationRate.Yaw = 75000;
	Super.PostBeginPlay();
}


function rotator AdjustToss(float projSpeed, vector projStart, int aimerror, bool leadTarget, bool warnTarget)
{
	local rotator FireRotation;
	local vector FireSpot;
	local actor HitActor;
	local vector HitLocation, HitNormal, FireDir;
	local float TargetDist, TossSpeed, TossTime;
	local int realYaw;
	local float Skill;
	local float Accuracy;	

	Skill = 5;
	if ( projSpeed == 0 )
		return AdjustAim(projSpeed, projStart, aimerror, leadTarget, warnTarget);
	if ( Target == None )
		Target = Enemy;
	if ( Target == None )
		return Rotation;
	FireSpot = Target.Location;
	TargetDist = VSize(Target.Location - ProjStart);

	if ( !Target.bIsPawn )
	{
		if ( (Region.Zone.ZoneGravity.Z != Region.Zone.Default.ZoneGravity.Z) 
			|| (TargetDist > projSpeed) )
		{
			TossTime = TargetDist/projSpeed;
			FireSpot.Z -= ((0.25 * Region.Zone.ZoneGravity.Z * TossTime + 200) * TossTime + 60);	
		}
		viewRotation = Rotator(FireSpot - ProjStart);
		return viewRotation;
	}					
	aimerror = aimerror * (11 - 10 *  
		((Target.Location - Location)/TargetDist 
			Dot Normal((Target.Location + 1.2 * Target.Velocity) - (ProjStart + Velocity)))); 
		aimerror = aimerror * (1.5 - 0.35 * (skill + FRand()));
	if ( !leadTarget || (accuracy < 0) )
		aimerror -= aimerror * accuracy;

	if ( leadTarget )
	{
		FireSpot += FMin(1, 0.7 + 0.6 * FRand()) * (Target.Velocity * TargetDist/projSpeed);
		if ( !FastTrace(FireSpot, ProjStart) )
			FireSpot = 0.5 * (FireSpot + Target.Location);
	}

	//try middle
	FireSpot.Z = Target.Location.Z;

	if ( (Target == Enemy) && !FastTrace(FireSpot, ProjStart) )
	{
		FireSpot = LastSeenPos;
	 	HitActor = Trace(HitLocation, HitNormal, FireSpot, ProjStart, false);
		if ( HitActor != None )
		{
			bFire = 0;
			bAltFire = 0;
			FireSpot += 2 * Target.CollisionHeight * HitNormal;
		}
	}

	// adjust for toss distance (assume 200 z velocity add & 60 init height)
//	if ( FRand() < 0.75 )
//	{
		TossSpeed = projSpeed + 0.4 * VSize(Velocity); 
		if ( (Region.Zone.ZoneGravity.Z != Region.Zone.Default.ZoneGravity.Z) 
			|| (TargetDist > TossSpeed) )
		{
			TossTime = TargetDist/TossSpeed;
			FireSpot.Z -= ((0.25 * Region.Zone.ZoneGravity.Z * TossTime + 200) * TossTime + 60);	
		}
//	}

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
	HitActor = Trace(HitLocation, HitNormal, ProjStart + FMin(VSize(FireSpot-ProjStart), 400) * FireDir, ProjStart, false); 
	if ( (HitActor != None) && (HitNormal.Z < 0.7) )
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
	}

	if ( warnTarget && (Pawn(Target) != None) ) 
		Pawn(Target).WarnTarget(self, projSpeed, FireDir); 

	//viewRotation = FireRotation;			
	return FireRotation;
}

function BrainBlastNotify()
{
//	Spawn( class'dnRocket_BrainBlastB', self,, Location, Rotation );
	local vector X,Y,Z;
	local dnElectricalBlast_A P;
	local vector Start;
	local rotator AdjustedAim;

	GetAxes( ViewRotation, X, Y, Z );
	//Start = Location;// + Weapon.CalcDrawOffset();
	Start = Location; 

	AdjustedAim = AdjustToss( 550, Start, 0.0, true, false );
	P = Spawn( class'dnElectricalBlast_A', self,, Start + vector( Rotation ) * 32, AdjustedAim );
	P.SetPhysics( PHYS_Falling );
	P.Velocity = Vector(P.Rotation) * 550;     
	P.Velocity.z += 200; 
}

function TentacleSwipeLeft()
{
	if( PodMeleeDamageTarget( 8, vector( Rotation ) * -1, class'TentacleDamage' ) )
	{
		DukeHUD( DukePlayer( Enemy ).MyHUD ).RegisterBloodSlash( 0 );
		DukePlayer( Enemy ).AddRotationShake( FRand()*0.5 + 0.15, 'Right' );
	}
}

function TentacleSwipeRight()
{
	if( PodMeleeDamageTarget( 8, vector( Rotation ) * -1, class'TentacleDamage' ) )
	{
		DukeHUD( DukePlayer( Enemy ).MyHUD ).RegisterBloodSlash( 7 );
		DukePlayer( Enemy ).AddRotationShake( FRand()*0.5 + 0.15, 'Left' );
	}
}

function bool PodMeleeDamageTarget(int hitdamage, vector pushdir, class<DamageType> DamType )
{
	local vector HitLocation, HitNormal, TargetPoint;
	local actor HitActor;
	local DukePlayer PlayerEnemy; 	
	
	// check if still in melee range
	if ( (VSize(Enemy.Location - Location) <= 64 * 1.4 + Enemy.CollisionRadius + CollisionRadius)
		&& ((Physics == PHYS_Flying) || (Physics == PHYS_Swimming) || ( Physics == PHYS_Falling ) || (Abs(Location.Z - Enemy.Location.Z) 
			<= FMax(CollisionHeight, Enemy.CollisionHeight) + 0.5 * FMin(CollisionHeight, Enemy.CollisionHeight))) )
	{	
		HitActor = Trace(HitLocation, HitNormal, Enemy.Location, Location, true);
		if ( HitActor != Enemy )
			return false;
		Enemy.TakeDamage(8 + Rand( 4 ), Self, HitLocation, pushdir, DamType);
		if( Enemy.IsA( 'DukePlayer' ) )
		{
			PlayerEnemy = DukePlayer( Enemy );
			PlayerEnemy.HitEffect( HitLocation, DamType, vect(0,0,0), false );
		}		
		return true;
	}
	return false;
}


function bool CanSpitAttack()
{
	local float Dist;

	Dist = VSize( Location - Enemy.Location );
	
	if( Dist > 180 )
		return true;

	return false;
}

function bool CanShock()
{
	local float Dist;

	Dist = VSize( Location - Enemy.Location );

	if( Dist < 360 && Dist > 180 )
		return true;
	
	return false;
}


function bool CanDirectlyReach( actor ReachActor )
{
	local vector HitLocation,HitNormal;
	local actor HitActor;
	local vector TestDir;

	TestDir = Location + ( ( Enemy.Location - Location ) * 5000 );
	TestDir.Z = Location.Z;

	HitActor = Trace( HitLocation, HitNormal, TestDir, Location, true );
	if( ( HitActor == ReachActor && LineOfSightTo( ReachActor ) ) || HitActor.IsA( 'SnatcherAdult' ) )
	{
		return true;
	}
	return false;
}

function ToggleRunShift()
{
	bRunShiftDisabled = false;
}

function PlayToRunning()
{
	//if( RunBMode == 1 )
	//	PlayAllAnim( 'RunBB', 2,, true );
	//else
	if( GetSequence( 0 ) != 'Run' )
		PlayAllAnim( 'RunB', 2,, true );
}
/*
AdjustFromWall:
01838		StrafeTo(Destination, Focus); 
01839		Destination = Focus; 
01840		Goto('Moving');
*/


state Attacking
{/*
	function HitWall(vector HitNormal, actor Wall)
	{
		broadcastmessage(" ** HITWALL" );
		if (Physics == PHYS_Falling)
			return;
		if ( Wall.IsA('Mover') && Mover(Wall).HandleDoor(self) )
		{
			if ( SpecialPause > 0 )
				Acceleration = vect(0,0,0);
			GotoState('Wandering', 'Pausing');
			return;
		}
		Focus = Destination;
		Destination = Enemy.Location;
		Focus = Destination;

		if (PickWallAdjust())
		{
			broadcastmessage( "*** PICKWALL ADJUST" );
			GotoState('Attacking', 'AdjustFromWall');
		}
		else
		{
			broadcastmessage( "PICK WALL FAILED" );
			MoveTimer = -1.0;
			PlayAllAnim( 'IdleA',, 0.1, true );
		}
	}
	*/

	function AnimEnd()
	{
	}

	function BeginState()
	{
		bBlockPlayers=true;
		bAvoidLedges=false;
	}


	function Timer( optional int TimerNum )
	{
		Enable( 'Bump' );
	}

/*	function HitWall( vector HitNormal, actor Wall )
	{
		if( !Wall.IsA( 'dnDecoration' ) )
		{
			if( !ActorReachable( Enemy ) )
			{
				PlayToWaiting();
				MoveTimer = -1.0;
				StopMoving();
				LastEnemyLocation = Enemy.Location;
				bWaitForEnemyMove = true;
				GotoState( 'Ambush', 'Burrow' );
				Disable( 'HitWall' );
			}
		}
	}*/

	function Bump( actor Other )
	{
		if( Other == Enemy && ( GetSequence( 0 ) != 'JumpAttckShortir' && GetSequence( 0 ) != 'JumpSlashLand' ) )
		{
			if( Other == Enemy && (!Enemy.bIsRenderActor || !Pawn(Enemy).bSnatched) )
			{
				if( GetSequence( 0 ) != 'AttckShort' && GetSequence( 0 ) != 'AttckShort' ) 
				{
					if( FRand() < 0.5 )
						PlayAllAnim( 'AttckShort', 1, 0.1, false );
						Enemy.TakeDamage(8, Self,Enemy.Location, vector( Rotation ) * 250, class'TentacleDamage');
				}
			}
		}
		else
			Super.Bump( Other );
	}

	function PlayTurnLeft()
	{
		PlayAllAnim( 'RunB', 1.75 , 0.1, true );
	}

	function PlayTurnRight()
	{
		PlayAllAnim( 'RunB', 1.75, 0.1, true );
	}

	function PlayTurn( vector TurnLocation )
	{
		local vector LookDir, OffDir;

		LookDir = vector( Rotation );

		OffDir = Normal( LookDir cross vect( 0, 0, 1 ) );

		if( ( OffDir dot( Location - TurnLocation ) ) > 0 )
			PlayTurnRight();
		
		else PlayTurnLeft();
	}

	function vector EnemyBoneLocation()
	{
		local MeshInstance Minst;
		local int bone;

		Minst = Enemy.GetMeshInstance();

		Bone = Minst.BoneFindNamed( 'Lip_U' );

		return Minst.MeshToWorldLocation( Minst.BoneGetTranslate( bone, true, false ) );
	}

AdjustFromWall:
	StrafeTo(Destination, Focus); 
	Destination = Focus; 
	Goto('Moving');



AttackSpit:
	StopMoving();
	if( NeedToTurn( Enemy.Location ) )
	{
		PlayTurn( Enemy.Location );
		TurnToward( Enemy );
		FinishAnim( 0 );
		//RotationRate.Yaw = Default.RotationRate.Yaw;
	}
	PlayAllAnim( 'AttckShort', 1, 0.1, false );
	FinishAnim( 0 );
	BrainBlastNotify();
	Goto( 'Begin' );

Attacking:
	if( FRand() < 0.5 )
		PlayAllAnim( 'AttckShort', 1, 0.1, false );
		Enemy.TakeDamage(8, Self,Enemy.Location, vector( Rotation ) * 250, class'TentacleDamage');
	FinishAnim( 0 );
	Goto( 'Begin' );

Begin:
	if( NeedToTurn( Enemy.Location ) )
	{
		PlayTurn( Enemy.Location );
		TurnToward( Enemy );
		FinishAnim( 0 );
		//RotationRate.Yaw = Default.RotationRate.Yaw;
	}
Moving:
	if( VSize( Enemy.Location - Location ) > 32 && /*CanDirectlyReach( Enemy )*/ !ActorReachable( Enemy ) )
	{
		if( /*!ActorReachable( Enemy ) ||*/ !FindBestPathToward( Enemy, true ) )
		{
			PlayAllAnim( 'IdleA',, 0.1, true );
			//GotoState( 'Snatcher' );
			Sleep( 0.5 );
			bWaitForEnemyMove = true;
			LastEnemyLocation = Enemy.Location;
			////GotoState( 'Ambush', 'Burrow' );
			Goto( 'Moving' );
		}
		else
		{
			PlayToRunning();
			Enable( 'AnimEnd' );
			MoveTo( Destination, 0.6 );
			Disable( 'AnimEnd' );
			//{
				Goto( 'Moving' );
			//}
		}
	}
	else if( ActorReachable( Enemy ) /*CanDirectlyReach( Enemy )*/ && VSize( Enemy.Location - Location ) > 64 )
	{
		//if( FRand() < 0.25 && CanBurrowMove() )
		//	GotoState( 'BurrowMove' );
		//else
		if( CanSpitAttack() && CanSee( Enemy ) && FRand() < 0.22 )
			Goto( 'AttackSpit' );
		else if( CanShock() && FRand() < 0.22 )
			Gotostate( 'Shocking' );
		//PlayAllAnim( 'RunB',2, 0.1, true );
		PlayToRunning();
		Enable( 'AnimEnd' );
		MoveTo( Location - 64 * Normal( Location - Enemy.Location), 0.6 );
		Disable( 'AnimEnd' );

	}
	if( VSize( Enemy.Location - Location ) <= 64 && CanSee( Enemy ) )
	{
		Goto( 'Attacking' );
	}
	else
	{
		Sleep( 0.0 );
		Goto( 'Moving' );
	}
	Sleep( 0.0 );
	Goto( 'Moving' );
}


// SHOCKING SHIT HERE




	function KillShockActors()
	{
		AmbientSound = None;

		if( MySpawnerA != None )
			MySpawnerA.Destroy();

		if( MySpawnerB != None )
			MySpawnerB.Destroy();

		if( MySpawnerC != None )
			MySpawnerC.Destroy();

		if( MyBeamA != None )
			MyBeamA.Destroy();

		if( MyBeamB != None )
			MyBeamB.Destroy();

		MyBeamA = None;
		MyBeamB = None;
		MySpawnerA = None;
		MySpawnerB = None;
		MySpawnerC = None;
	}

	function Actor ShockTarget()
	{
		local MeshInstance MinstA, MinstB;
		local int BoneA, BoneB;
		local actor HitActor;
		local vector HitNormal, HitLocation;
		local bool bHitEnemy;
		local vector ZDiff, EndTrace;

		MinstA = GetMeshInstance();
		MinstB = Enemy.GetMeshInstance();

		BoneA = MinstA.BoneFindNamed( 'Hand_L' );
		BoneB = MinstB.BoneFindNamed( 'Head' );

		ZDiff = Enemy.Location - Location;
		ZDiff.X = 0;
		ZDiff.Y = 0;
	//	if( ZDiff.Z < 0 )
	//		ZDiff.Z *= -1;
		EndTrace = Location /*+ ZDiff*/ + Vector( Rotation ) * 750;
	//	EndTrace = Enemy.Location - Location;
	//	EndTrace.X = 0;
	//	EndTrace.Y = 0;
	//	EndTrace *= 750;

///		EndTrace.Z += ZDiff.Z;
	//	if( ZDiff.Z > 0 )
			HitActor = Trace( HitLocation, HitNormal, EndTrace, Location + ZDiff, true );
	//	else
	//		HitActor = Trace( HitLocation, HitNormal, EndTrace + ZDiff, Location, true );

		if( HitActor == Enemy )
		{
			bHitEnemy = true;
			MySpawnerC = Spawn( class'dnRobotShockFX_Spawner1', Enemy );
			MySpawnerC.Tag = 'HitMe';
			MySpawnerC.AttachActorToParent( Enemy, true, true );
			MySpawnerC.MountType = MOUNT_MeshBone;
			MySpawnerC.SetPhysics( PHYS_MovingBrush );
			MySpawnerC.MountMeshItem = 'Chest';
			ShockTime = 3;
			MyBeamA = Spawn( class'dnRobotShockFX_SparkBeamA_Hit', self );
			MyBeamB = Spawn( class'dnRobotShockFX_SparkBeamA_Hit', self );
//			AmbientSound = Sound'a_edf.Robot.EDFRobotEZapLp3';
		}
		else if( HitActor != None )
		{
			MySpawnerC = Spawn( class'dnRobotShockFX_Spawner1', Self,, HitLocation );
			MySpawnerC.Tag = 'HitMe';
			MySpawnerC.SetPhysics( PHYS_None );
			ShockTime = 1;
			MyBeamA = Spawn( class'dnRobotShockFX_SparkBeamA_Hit', self );
			MyBeamB = Spawn( class'dnRobotShockFX_SparkBeamA_Hit', self );
//			AmbientSound = Sound'a_edf.Robot.EDFRobotEZapLp3';
		}
		else
		{
			MySpawnerC = Spawn( class'dnRobotShockFX_Spawner1', Self,, Location + vector( Rotation ) * 750 );
			MySpawnerC.SetPhysics( PHYS_None );
			MySpawnerC.Tag = 'HitMe';
			MySpawnerC.SetPhysics( PHYS_None );
			ShockTime = 1;
			MyBeamA = Spawn( class'dnRobotShockFX_SparkBeamA_Miss', self );
			MyBeamB = Spawn( class'dnRobotShockFX_SparkBeamA_Miss', self );
//			PlaySound( sound'EDFRobotEZapMiss01', SLOT_None, SoundDampening * 0.96 );
		}
		bShocking = true;
		
//		MyBeamA = Spawn( class'dnRobotShockFX_SparkBeamA', self );
			MyBeamA.DestinationActor[ 0 ] = MySpawnerC;
			MyBeamA.Event = 'HitMe';
			MyBeamA.AttachActorToParent( self, true, true );
			MyBeamA.MountType = MOUNT_MeshBone;
			MyBeamA.SetPhysics( PHYS_MovingBrush );
			MyBeamA.MountMeshItem = 'Head';

//		MyBeamB = Spawn( class'dnRobotShockFX_SparkBeamA', self );
		MyBeamB.DestinationActor[ 0 ] = MySpawnerC;
		MyBeamB.Event = 'HitMe';
		MyBeamB.AttachActorToParent( self, true, true );
		MyBeamB.MountType = MOUNT_MeshBone;
		MyBeamB.SetPhysics( PHYS_MovingBrush );
		MyBeamB.MountMeshItem = 'Head';

		SoundRadius=128;
	    SoundVolume=255;
		return HitActor;
	}	

	
state Shocking
{
	ignores Bump;

	function BeginState()
	{
		//log( self$"== Shocking state entered" );
	}
	
	function EndState()
	{
		KillShockActors();
	}
	
StopShocking:
	FinishAnim( 0 );
	KillShockActors();
	PlayerPawn( Enemy ).RemoveDOT( DOT_Electrical );
	PlayAllAnim( 'AttckLong_Stop',, 0.1, false );
	FinishAnim( 0 );
	PlayToWaiting();
	bShocking = false;
	bCanPlayPain = true;
	GotoState('Attacking');


Begin:
	bCanPlayPain = false;
	if( NeedToTurn( Enemy.Location ) )
	{
		TurnToward( Enemy );
		FinishAnim( 0 );
	}
		PlayAllAnim( 'AttckLong_Start', 1.3, 0.1, false );
		MySpawnerA = Spawn( class'dnRobotShockFX_Spawner1', self );
		MySpawnerA.AttachActorToParent( self, true, true );
		MySpawnerA.MountType = MOUNT_MeshBone;
		MySpawnerA.SetPhysics( PHYS_MovingBrush );
		MySpawnerA.MountMeshItem = 'Head';
		MySpawnerB = Spawn( class'dnRobotShockFX_Spawner1', self );
		MySpawnerB.AttachActorToParent( self, true, true );
		MySpawnerB.MountType = MOUNT_MeshBone;
		MySpawnerB.SetPhysics( PHYS_MovingBrush );
		MySpawnerB.MountMeshItem = 'Head';

	FinishAnim( 0 );
		PlayAllAnim( 'AttckLong_Loop',, 0.2, true );
	ShockedTarget = ShockTarget();

	if( PlayerPawn( Enemy ) != None && ShockedTarget == Enemy )
		PlayerPawn( Enemy ).AddDOT( DOT_Electrical, ShockTime, 0.25, 2.0, Self );
	else if( ShockedTarget.IsA( 'dnDecoration' ) )
		ShockedTarget.TakeDamage( 50, self, ShockedTarget.Location, vector( Rotation ) * 250, class'ElectricalDamage' );
}

state Ambush
{
	ignores SeePlayer, EnemyNotVisible, Bump, Touch;

	function BeginState()
	{
		SetTimer( CheckAmbushFrequency, true );
	}

	function Timer( optional int TimerNum )
	{
		local Pawn P;

		if( Enemy != None && bWaitForEnemyMove )
		{
			if( ( Enemy.Location == LastEnemyLocation ) || VSize( Enemy.Location - LastEnemyLocation ) < 48 )
			{
				return;
			}
			else
				bWaitForEnemyMove = false;
		}

		for( P = Level.PawnList; P != None; P = P.NextPawn )
		{
			if( P.IsA( 'PlayerPawn' ) )
			{
				Enemy = P;
		
				SetCollision( Default.bCollideActors, Default.bBlockActors, Default.bBlockPlayers );

				if( VSize( P.Location - Location ) < 1024 )
				{
					bBurrowAmbush = false;
					GotoState( 'Ambush', 'Rise' );
					SetTimer( 0.0, false );
				}
				SetCollision( false, false, false );
			}
		}
	}

Burrow:
	PlayAllAnim( 'BurrowDn',, 0.12, false );
	FinishAnim( 0 );
	PlayAllAnim( 'BurrowIdle',, 0.1, true );
	bHidden = true;
	Goto( 'Begin' );

Rise:
	TurnToward( Enemy );
	bHidden = false;
	PlayAllAnim( 'BurrowUp',, 0.1, false );
	FinishAnim( 0 );
	PlayAllAnim( 'IdleA',, 0.12, true );
	GotoState( 'Attacking' );

Begin:
	PlayAllAnim( 'BurrowIdle',, 0.1, true );
	bHidden = true;
}
				
auto state Startup
{
	function Bump( actor Other )
	{
		if( Other.IsA( 'PlayerPawn' ) && Other != None )
		{
			Enemy = Other;
			GotoState( 'Attacking' );
		}
	}

	function BeginState()
	{
		Enable( 'SeePlayer' );
	}

	function SeePlayer( actor Seen )
	{
		Enemy = Seen;
		GotoState( 'Attacking' );
	}

	function Timer( optional int TimerNum )
	{
	}

	function AnimEnd()
	{
		if( GetSequence( 0 ) == 'IdleB' )
		{
			PlayAllAnim( 'IdleA',, 0.1, true );
		}
	}

Rise:
	TurnToward( Enemy );
	Mesh = Default.Mesh;
	bHidden = false;
	PlayAllAnim( 'BurrowUp',, 0.1, false );
	FinishAnim( 0 );
	PlayAllAnim( 'IdleA',, 0.12, true );
	GotoState( 'Attacking' );
	
Begin:
	SetPhysics( PHYS_Falling );
	WaitForLanding();
	SetPhysics( PHYS_Walking );
	if( bBurrowAmbush )
		GotoState( 'Ambush' );
WaitLoop:	
	Enable( 'AnimEnd' );
	PlayToWaiting();
	Sleep( 10.0 + Rand( 20 ) );
	Goto( 'WaitLoop' );
}

function TakeDamage( int Damage, Pawn InstigatedBy, vector HitLocation, vector Momentum, class<DamageType> DamageType )
{
	Momentum *= 0;

	if( ClassIsChildOf( DamageType, class'PoisonDamage' ) )
		return;
	else
	{
		if( Enemy == None )
			Enemy = InstigatedBy;
		Super.TakeDamage( Damage, InstigatedBy, HitLocation, Momentum, DamageType );
		if( bCanPlayPain && Physics != PHYS_Falling && ( Health > 0 && Health < ( Default.Health * 0.5 ) ) && GetStateName() != 'TakeHit' )
			GotoState( 'TakeHit' );
	}
}

function PlayTempPain( optional float TweenTime )
{
	local int RandChoice;

	RandChoice = Rand( 3 );

	Switch( RandChoice )
	{
		Case 0: 
			PlayAllAnim( 'PainA',, 0.1, false );
			break;
		Case 1:
			PlayAllAnim( 'PainB',, 0.1, false );
			break;
		Case 2:
			PlayAllAnim( 'PainC',, 0.1, false );
			break;
	}
}



function PainTimer()
{
	bCanPlayPain = true;
}

function SetPainDisabled()
{
	bCanPlayPain = false;

	SetCallbackTimer( 2.0, false, 'PainTimer' );
}

state TakeHit 
{
Burrow:
	PlayAllAnim( 'BurrowDn',, 0.12, false );
	FinishAnim( 0 );
	PlayAllAnim( 'BurrowIdle',, 0.1, true );
	bHidden = true;
	Sleep( 5.0 );
	TurnToward( Enemy );
	bHidden = false;
	PlayAllAnim( 'BurrowUp',, 0.12, false );
	FinishAnim( 0 );
	PlayAllAnim( 'IdleA',, 0.12, false );
	Sleep( 0.12 );
	GotoState( 'Attacking' );

Begin:
	StopMoving();
	PlayTempPain( 0.12 );
	FinishAnim( 0 );
	PlayAllAnim( 'IdleA',, 0.1, true );
	SetPainDisabled();
	GotoState( 'Attacking' );
}

function Carcass SpawnCarcass( optional class<DamageType> DamageType, optional vector HitLocation, optional vector Momentum )
{
	local carcass carc;

	carc = Spawn( CarcassType,,,,,true );
	if( carc == None )
		return None;
	carc.Initfor( self );
	carc.MeshDecalLink = MeshDecalLink;
	return carc;
}

function SpawnGibbedCarcass( optional class<DamageType> DamageType, optional vector HitLocation, optional vector Momentum )
{
	local carcass carc;

	carc = Spawn(CarcassType);
	if ( carc != None )
	{
		carc.InitFor(self);
		carc.ChunkDamageType	= DamageType;
		carc.ChunkUpBlastLoc	= HitLocation;
		carc.BlastVelocity		= Momentum;
		carc.ChunkCarcass();
	}
	Super.SpawnGibbedCarcass( DamageType, HitLocation, Momentum );
}

function PlayDying( class<DamageType> DamageType, vector HitLocation)
{
	local int RandChoice;

	TempDam = DamageType;
	TempHitLocation = HitLocation;

	RandChoice = Rand( 3 );
	
//	RandChoice = 0;
	Switch( RandChoice )
	{
		Case 0:
//			PlayAllAnim( 'DeathA',, 0.1, false );
			PlayAllAnim( 'DeathB',, 0.1, false );
			break;
		Case 1:
			PlayAllAnim( 'DeathB',, 0.1, false );
			break;
		Case 2:
			PlayAllAnim( 'DeathC',, 0.1, false );
			break;
	}
}
function Died( Pawn Killer, class<DamageType> DamageType, vector HitLocation, optional Vector Momentum )
{
	local pawn OtherPawn;
	local actor A;
	local EPawnBodyPart BodyPart;

	TempMomentum = Momentum;

	if ( bDeleteMe )
		return; // Already destroyed...

	// No DOT.
	WipeDOTList();

	// Set our health to zero...unless we're already negative...
	Health = Min(0, Health);

	// Send a killed notification!
	for ( OtherPawn=Level.PawnList; OtherPawn!=None; OtherPawn=OtherPawn.nextPawn )
		OtherPawn.Killed( Killer, Self, DamageType );

	// Notify the game that a player was killed
	Level.Game.Killed( Killer, Self, DamageType );

	// Drop anything we might be carrying.
	if ( CarriedDecoration != None )
	{
		DropDecoration(,true);
		CarriedDecoration = None; 
	}

	// Trigger any death events.
	if( Event != '' )
		foreach AllActors( class 'Actor', A, Event )
			A.Trigger( Self, Killer );

	// Play the dying animation and effects...
	PlayDying( DamageType, HitLocation );

	// If the game is over, that's it.
	if ( Level.Game.bGameEnded )
	{
		Weapon = None;
		Level.Game.DiscardInventory(Self);
		HidePlayer();
		return;
	}

	// Otherwise, notify the client.
	if ( RemoteRole == ROLE_AutonomousProxy )
	{
		ClientDying( DamageType, HitLocation );
	}

	// Move us to the dead state.
	//SetControlState( CS_Dead );

	if( GetSequence( 0 ) == 'DeathA' ) 
	{
		GotoState( 'Dying' );
		return;
	}
	SetControlState( CS_Dead );
	// Destroy us if we should be gibbed.
	if ( ShouldBeGibbed( TempDam ) )
		SpawnGibbedCarcass( TempDam, TempHitLocation, TempMomentum );
	else
		SpawnCarcass( TempDam, TempHitLocation, TempMomentum );

	// Remove effects actors.
	RemoveEffects();

	// Remove our weapon reference.
	Weapon = None;

	// Destroy the inventory;
	Level.Game.DiscardInventory(Self);
	
	if( Killer != None && Killer.IsA( 'PlayerPawn' ) )
	{
		PlayerPawn( Killer ).AddEgo( 8 );
	}
	
	Destroy();
}

state Dying
{
Begin:
	FinishAnim( 0 );
	// Destroy us if we should be gibbed.
	SpawnCarcass( TempDam, TempHitLocation, TempMomentum );

	// Remove effects actors.
	RemoveEffects();

	// Remove our weapon reference.
	Weapon = None;

	// Destroy the inventory;
	Level.Game.DiscardInventory(Self);

	Destroy();
}

function PlayTestAnim(name Sequence, optional float Rate, optional float TweenTime, optional bool bLooping, optional bool bInterrupt )
{
	GetMeshInstance();
	if (MeshInstance==None)
		return;

	if ((MeshInstance.MeshChannels[0].AnimSequence == Sequence)
	 && ((Sequence=='None') || (IsAnimating(0) && !bInterrupt)))
	{
		return; // already playing
	}
	
	if (Rate == 0.0) 
		Rate = 1.0; // default
	if (TweenTime == 0.0) TweenTime = -1.0; // default

	if (bLooping)
		LoopAnim(Sequence, Rate, TweenTime);
	else
		PlayAnim(Sequence, Rate, TweenTime);
}

function PlayToWaiting( optional float TweenTime )
{
	local int RandChoice;

	if( TweenTime == 0 )
		TweenTime = 0.1;

	RandChoice = Rand( 2 );

	if( RandChoice == 0 )
		PlayAllAnim( 'IdleA',, TweenTime, true );
	else
		PlayAllAnim( 'IdleB',, TweenTime,	false );
}

event MayFall()
{
	bCanJump = true;
}

function Tick(float inDeltaTime)
{	
	if (!PlayerCanSeeMe())
	{
		return;
	}

	TopAnimBlend = UpdateRampingFloat(TopAnimBlend, DesiredTopAnimBlend, TopAnimBlendRate*inDeltaTime);
	BottomAnimBlend = UpdateRampingFloat(BottomAnimBlend, DesiredBottomAnimBlend, BottomAnimBlendRate*inDeltaTime);
	SpecialAnimBlend = UpdateRampingFloat( SpecialAnimBlend, DesiredSpecialAnimBlend, SpecialAnimBlendRate*inDeltaTime);
	GetMeshInstance();
	if (MeshInstance!=None)
	{
		MeshInstance.MeshChannels[1].AnimBlend = TopAnimBlend;
		MeshInstance.MeshChannels[2].AnimBlend = BottomAnimBlend;
		MeshInstance.MeshChannels[4].AnimBlend = SpecialAnimBlend;

		if (DesiredTopAnimBlend>=1.0 && TopAnimBlend>=1.0)
		{
			MeshInstance.MeshChannels[1].AnimSequence = 'None';
		}
		if (DesiredBottomAnimBlend>=1.0 && BottomAnimBlend>=1.0)
			MeshInstance.MeshChannels[2].AnimSequence = 'None';
		if( DesiredSpecialAnimBlend>=1.0 && SpecialAnimBlend>=1.0)
			MeshInstance.MeshChannels[4].AnimSequence = 'None';
	}
	// Shrinking tick.
	TickShrinking( inDeltaTime );
	
	TickTracking( inDeltaTime );
	if( bShocking )
	{
		if( Enemy.IsA( 'HumanNPC' ) && Pawn( Enemy ).GetSequence( 0 ) != 'A_PainShake' )
		{
			Pawn( Enemy ).PlayTopAnim( 'None' );
			Pawn( Enemy ).PlayAllAnim( 'A_PainShake', 1.7, 0.1, true );
		}

		if( ShockedTarget == Enemy && PlayerPawn( ShockedTarget ) != None )
			PlayerPawn( Enemy ).AddRotationShake( 0.05 );
		bForcePeriphery = true;
		if( !CanSee( Enemy ) )
			CurrentShockTime = ShockTime;
		bForcePeriphery = false;

		if( CurrentShockTime < ShockTime )
			CurrentShockTime += inDeltaTime;
		else
		//if(  VSize( Location - MyThing.Location ) > AIMeleeRange * 1.25 )
		{
			if( ShockedTarget.IsA( 'NPC' ) )
			{
				if( FRand() < 0.5 )
					ShockedTarget.TakeDamage( Pawn( ShockedTarget ).Health, self, ShockedTarget.Location, vector( Rotation ) * 250, class'ElectricalDamage' );
				else
					ShockedTarget.TakeDamage( 50, self, ShockedTarget.Location, vector( Rotation ) * 250, class'ElectricalDamage' );
				ShockedTarget = None;
				Enemy = None;
			}

			CurrentShockTime = 0;
			bShocking = false;
			if( Pawn( Enemy ).GetSequence( 0 ) == 'A_PainShake' ) 
				Pawn( Enemy ).PlayToWaiting();
			GotoState( 'Shocking', 'StopShocking' );
		}
	}
}

simulated event bool OnEvalBones(int Channel)
{
//	if (!bHumanSkeleton)
//		return false;

	// Update head.
    if (Channel == 10)
	{
		if( !PlayerCanSeeMe() )
			return false;
		if( Health > 0 )
		{
			EvalBlinking();
			EvalHeadLook();
			EvalShrinkRay();
		}	
//		if( !bNoLipSync )
			EvalLipSync();
	}

	return true;
}



DefaultProperties
{
     Health=115
     Mesh=dukemesh'modpack.Enemies.teslaraptor'
     DrawType=DT_Mesh
     GroundSpeed=495
     PathingCollisionHeight=39
     PathingCollisionRadius=17
     bModifyCollisionToPath=true
	 CollisionHeight=39
	 CollisionRadius=17
	 CarcassType=class'HumanPawnCarcass'
     AmbushRadius=256.000000
     CheckAmbushFrequency=0.500000
	 MaxStepHeight=30
	 bIsPlayer=true
	 jumpz=-1.0
	 //bCanJump=true
	 bCanJump=false
	 //SpecialHeight=20
     bFlammable=true
	 ImmolationClass="dngame.dnPawnImmolation"
	 ShrinkClass="dngame.dnPawnShrink"
	 FreezeClass="dngame.dnPawnFreeze"
	 //MinHitWall=400
	 BaseEyeheight=20
}
