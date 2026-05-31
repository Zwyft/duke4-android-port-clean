class TurretMountProtonRPG extends TurretMountProton;

var rotator Offset;
var class<Projectile> Rocket;
// Generic logic for firing projectiles.  The projectiles themselves implement their functionality.
function Projectile ProjectileFire( class<projectile> ProjClass, float ProjSpeed, bool bWarn, vector inFireOffset )
{
	local Vector Start, End, X, Y, Z, HitLocation, HitNormal;
	local float BestAim, BestDist;
	local actor BestTarget, HitActor;
	local float Dist;
	local Projectile Proj;

	Offset = Rotation;
	Owner.MakeNoise( Instigator.SoundDampening );
	GetAxes( Instigator.ViewRotation, X, Y, Z );
	Start = Owner.Location + Instigator.BaseEyeHeight * vect(0,0,1) + X*10;
	End = Location + vector( Offset ) * TraceDistance;
	bestAim = 0.93;
	BestTarget = Pawn(Owner).PickTarget( BestAim, BestDist, vector( Pawn(Owner).Rotation ), Pawn(Owner).Location );
	if (BestTarget != None && (BestTarget.IsA('AlienPig') || BestTarget.IsA('Octabrain')))
	{
		Dist = VSize(BestTarget.Location - Location);
		Pawn(BestTarget).NotifyDodge( Start+End * Dist );
	}
	Proj = Spawn(ProjClass,,, Start,Offset);

	return Proj;
}

function FireTurret(optional vector Target)
{
	ProjectileFire(Rocket, 512, false, Location); 
}

function Tick(float DeltaTime)
{
	Offset = Rotation;
	Super.Tick(DeltaTime);
}

function PostBeginPlay()
{
	Rocket = class<Projectile>(DynamicLoadObject( "dnGame.EDFRocket", class'Class' ) );
	Super.PostBeginPlay();
}