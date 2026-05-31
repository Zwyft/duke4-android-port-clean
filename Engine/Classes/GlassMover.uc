/*-----------------------------------------------------------------------------
	GlassMover
-----------------------------------------------------------------------------*/
class GlassMover extends Mover;

var () class<GlassShatterEffect>	GlassParticleSystem;
var () GlassShatterEffect			GlassParticleSystemActor;

function TakeDamage( int Damage, Pawn InstigatedBy, Vector HitLocation, 
					 Vector Momentum, class<DamageType> DamageType )
{
	local texture t;
	local vector SurfBase, SurfU, SurfV, SurfUSize, SurfVSize, IncomingHitVector;

	if ( GlassParticleSystemActor == none )
	{
		GlassParticleSystemActor = Spawn( GlassParticleSystem,,, HitLocation, Rotator(InstigatedBy.Location - HitLocation) );
		Super.TakeDamage( Damage, InstigatedBy, HitLocation, Momentum, DamageType );
	}
}

DefaultProperties
{
	MoveTime=0.000000
	bTriggerOnceOnly=true
	bDamageTriggered=true
	bTranslucentMover=true
	InitialState=TriggerToggle
	RemoteRole=ROLE_SimulatedProxy
	GlassParticleSystem=class'GlassShatterEffect'
}
