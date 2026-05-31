//=============================================================================
// Z1_Dukes_Guide                       11/17/2022 - LiquidOtacon
//=============================================================================
class Z1_Dukes_Guide   extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Paper1'
     FragType(1)=Class'dnParticles.dnDebris_SmokeSubtle'
     FragType(2)=Class'dnParticles.dnDebrisMesh_GenericTiny1'
     FragType(3)=Class'dnParticles.dnDebrisMesh_GenericTiny1a'
     FragType(4)=Class'dnParticles.dnDebrisMesh_GenericTiny1b'
     SpawnOnHit=Class'dnParticles.dnBulletFX_FabricSpawner'
     DestroyedSound=Sound'a_impact.wood.ImpactWood42'
     MassPrefab=MASS_Light
     HealthPrefab=HEALTH_Easy
     bLandLeft=True
     bLandRight=True
     LandFrontCollisionRadius=8.000000
     LandFrontCollisionHeight=1.350000
     LandSideCollisionRadius=8.000000
     LandSideCollisionHeight=1.350000
     bPushable=True
     Grabbable=True
     MeshFlameClass=Class'dnParticles.dnFlameThrowerFX_ObjectBurn_Small'
     PlayerViewOffset=(X=0.000000,Y=0.000000,Z=0.000000)
     ItemName="Duke's Guide to the Internet"
     bFlammable=True
     CollisionRadius=4.000000
     CollisionHeight=5.750000
     Physics=PHYS_Falling
     Mass=1.000000
     Mesh=DukeMesh'c_zone1_vegas.study.dukes_guide'
}
