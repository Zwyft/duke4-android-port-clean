class EDFHeavyWepsRPG extends EDFHeavyWeps;

//We have a bit of work here to do.... 
//Needs a special state for firing rockets to not shoot like a minigun

function MountSpecialActors()
{
	MinigunLeft = Spawn( class'EDFMiniGunRPG', self );
	MinigunLeft.AttachActorToParent( self, true, true );
	MinigunLeft.MountType = MOUNT_MeshSurface;
	MinigunLeft.MountMeshItem = 'MinigunL';
	MinigunLeft.SetPhysics( PHYS_MovingBrush );
		
	MinigunRight = Spawn( class'EDFMiniGunRPG', self );
	MinigunRight.AttachActorToParent( self, true, true );
	MinigunRight.MountType = MOUNT_MeshSurface;
	MinigunRight.MountMeshItem = 'MinigunR';
	MinigunRight.SetPhysics( PHYS_MovingBrush );

	MiniGunLeft.LoopAnim( 'Centered' );
	MiniGunRight.LoopAnim( 'Centered' );		
	
	GunMountL = spawn( class'TurretMountProtonRPG', MiniGunLeft );
	GunMountL.AttachActorToParent( MiniGunLeft, true, true );
	GunMountL.MountType = MOUNT_MeshSurface;
	GunMountL.MountMeshItem = 'MuzzleMount';
	GunMountL.SetPhysics( PHYS_MovingBrush );

	GunMountR = spawn( class'TurretMountProtonRPG', MiniGunRight );
	GunMountR.AttachActorToParent( MiniGunRight, true, true );
	GunMountR.MountType = MOUNT_MeshSurface;
	GunMountR.MountMeshItem = 'MuzzleMount';
	GunMountR.SetPhysics( PHYS_MovingBrush );

	GeneralCollisionLeft = Spawn( class'ProtonCollisionActor', self );
	GeneralCollisionLeft.AttachActorToParent( self, true, true );
	GeneralCollisionLeft.MountType = MOUNT_MeshSurface;
	GeneralCollisionLeft.MountOrigin.X = 3;
	GeneralCollisionLeft.MountMeshItem = 'MiniGunL';
	GeneralCollisionLeft.SetPhysics( PHYS_MovingBrush );
	GeneralCollisionLeft.MyGun = MinigunLeft;

	GeneralCollisionRight = Spawn( class'ProtonCollisionActor', self );
	GeneralCollisionRight.AttachActorToParent( self, true, true );
	GeneralCollisionRight.MountType = MOUNT_MeshSurface;
	GeneralCollisionRight.MountOrigin.X = 3;
	GeneralCollisionRight.MountMeshItem = 'MiniGunR';
	GeneralCollisionRight.SetPhysics( PHYS_MovingBrush );
	GeneralCollisionRight.MyGun = MinigunRight;
}

//We need to Override a lot of the firing logic. 

state Firing
{
	ignores Bump;

	function BeginState()
	{
		Disable( 'SeePlayer' );
	}

	function EnemyNotVisible()
	{
		OldHeadTrackingActor = HeadTrackingActor;
		HeadTrackingActor = None;
		bContinueFire = true;
		Disable( 'EnemyNotVisible' );
		Enable( 'SeePlayer' );
		SetCallbackTimer( ( Rand( 2 ) + 2 ), true, 'DisableContinueFire' );
	}

	function SeePlayer( actor Seen )
	{
		if( bContinueFire )
		{
			bContinueFire = false;
			Disable( 'SeePlayer' );
			EndCallbackTimer( 'DisableContinueFire' );
			HeadTrackingActor = OldHeadTrackingActor;
			Enable( 'EnemyNotVisible' );
		}
	}

Turning:
	HeadTrackingActor = Enemy;
	if(  MustTurn() )
	{
		Destination = Enemy.Location;
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Turning' );
	}	
	Goto( NextLabel );

Seen:
	NextLabel = 'Seen';
	if( MustTurn() )

	{
		Destination = Enemy.Location;
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'Seen' );
	}

	if( bFire == 0 || GetSequence( 0 ) == 'A_RobotIdleActive' )
	{
		//if( GetSequence( 1 ) != 'T_RobotFire' )
		//{
		//	PlayRobotFireStart();
		//	//PlaySound( sound'VStartSpinLp07', SLOT_Talk );
		//	FinishAnim( 0 );
		//	PlayAllAnim( 'A_RobotIdleActiveFire',, 0.1, true );
		//}
		if( MinigunLeft != None )
			MinigunLeft.PlayFireStart();
		if( MinigunRight != None )
			MinigunRight.PlayFireStart();
		SetCallbackTimer( 1.1, true, 'FireGuns' );
	}
TurnFire:
	if( !bContinueFire && ( ( Rotator( Enemy.Location - Location ) - Rotation ).Yaw != 0 && ( Rotator( Enemy.Location - Location ) - rotation ).Yaw != -65536 ) )
	{
		Destination = Enemy.Location;
		bIsTurning = true;
		Sleep( 0.1 );
		Goto( 'TurnFire' );
	}
	Sleep( 0.1 );
	Goto( 'TurnFire' );

Begin:
	//PlayTopAnim( 'None' );
	//PlayToWaiting( 0.12 );
	if( bFire == 0 )
	{
		Goto( 'Seen' );
	}
	else
		Goto( 'TurnFire' );
}

function FireGuns()
{
	local vector TargetVector;
	local rotator OldGunMountRotLeft, OldGunMountRotRight;
	local bool bShotSoundPlayed;

	if( bContinueFire )
		TargetVector = LastSeenSpot;
	else
		TargetVector = Enemy.Location;

	if( GetStateName() != 'GunLost') //&& !MustTurn() )
	{
		bFire = 1;
		LastSeenSpot = TargetVector;
		if(FRand() > 0.5)
		{
			if( MinigunLeft != None )
			{
				if( MinigunLeft.bReadyToFire )
				{
					GunMountL.NewEnemy = Pawn( Enemy );
					OldGunMountRotLeft = GunMountL.Rotation;
					GunMountL.SetRotation( Rotator( TargetVector - GunMountL.Location ) );
					GunMountL.FireTurret();
					GunMountL.SetRotation( OldGunMountRotLeft );
					GunMountL.MuzzleFlash();
					PlaySound( sound'RPGFire01' );
					bShotSoundPlayed = true;
					PlayRobotFireLoop();
	
				}
				else if( MinigunLeft.AnimSequence != 'FireStart' )
					MiniGunLeft.PlayFireStart();
			}
		}
		else
		{
			if( MinigunRight != None )
			{
				if( MinigunRight.bReadyToFire )
				{
					GunMountR.NewEnemy = Pawn( Enemy );
					OldGunMountRotRight = GunMountR.Rotation;
					GunMountR.SetRotation( Rotator( TargetVector - GunMountR.Location ) );
					GunMountR.FireTurret();
					GunMountR.SetRotation( OldGunMountRotRight );
					GunMountR.MuzzleFlash();
					if( !bShotSoundPlayed )
						PlaySound( sound'RPGFire01' );
					PlayRobotFireLoop();
				}
				else if( MinigunRight.AnimSequence != 'FireStart' )
					MinigunRight.PlayFireStart();
			}
		}
	}
	else
	{
		MinigunLeft.PlayFireStop();
		MinigunRight.PlayFireStop();
	}
	if( VSize( Location - TargetVector ) >= AIMeleeRange )
		GotoState( 'ApproachingEnemy' );
}
