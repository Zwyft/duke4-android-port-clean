//=============================================================================
// Z1_DukC_Bandolier.
// Keith Schuler 3/18/99 ======================================================
class Z1_DukC_Bandolier extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Fabric1'
     FragType(1)=Class'dnParticles.dnDebris_SmokeSubtle'
     FragType(2)=Class'dnParticles.dnDebrisMesh_Inflatable'
     FragType(3)=Class'dnParticles.dnDebrisMesh_InflatableA'
     FragType(4)=Class'dnParticles.dnDebrisMesh_InflatableB'
     SpawnOnHit=Class'dnParticles.dnBulletFX_FabricSpawner'
     DestroyedSound=Sound'a_impact.Debris.ImpactDeb008'
     Mesh=DukeMesh'c_zone1_vegas.DukC_Bandolier'
     CollisionRadius=6.000000
     CollisionHeight=3.000000
}
