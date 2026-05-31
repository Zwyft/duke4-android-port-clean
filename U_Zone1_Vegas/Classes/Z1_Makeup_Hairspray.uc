//=============================================================================
// Z1_Makeup_Hairspray                                LiquidOtacon 10/30/2022
//=============================================================================
class Z1_Makeup_Hairspray extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Smoke_Small1'
     FragType(2)=Class'dnParticles.dnDebrisMesh_GenericTiny1'
     FragType(3)=Class'dnParticles.dnDebrisMesh_GenericTiny1a'
     DestroyedSound=Sound'a_impact.Debris.ImpactDeb008'
     MassPrefab=MASS_Light
     HealthPrefab=HEALTH_Easy
     bLandLeft=True
     bLandRight=True
     LandFrontCollisionRadius=2.000000
     LandFrontCollisionHeight=2.000000
     LandSideCollisionRadius=2.000000
     LandSideCollisionHeight=2.000000
     bPushable=True
     Grabbable=True
     PlayerViewOffset=(X=0.750000,Y=-1.550000,Z=2.250000)
     BobDamping=0.975000
     ItemName="Plastihold"
     CollisionRadius=2.000000
     CollisionHeight=2.000000
     Physics=PHYS_Falling
     Mesh=DukeMesh'c_zone1_vegas.makeup_hairspray'
}
