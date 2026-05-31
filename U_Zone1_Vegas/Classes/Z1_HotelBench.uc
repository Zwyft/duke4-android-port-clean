//=============================================================================
// Z1_HotelBench							meowsandstuff 20/06/2022
//=============================================================================
class Z1_HotelBench extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Fabric1'
     FragType(1)=Class'dnParticles.dnDebris_Wood1'
     FragType(2)=Class'dnParticles.dnDebrisMesh_Generic1'
     FragType(3)=Class'dnParticles.dnDebrisMesh_Generic1a'
     FragType(4)=Class'dnParticles.dnDebrisMesh_Generic1b'
     FragType(5)=Class'dnParticles.dnDebris_Smoke'
     FragType(6)=Class'dnParticles.dnDebris_Fabric1'
     SpawnOnHit=Class'dnParticles.dnBulletFX_FabricSpawner'
     bPushable=True
     ItemName="Bench"
     bFlammable=True
     CollisionRadius=22.000000
     CollisionHeight=27.000000
     Physics=PHYS_Falling
     Mesh=DukeMesh'c_zone1_vegas.hotelbench'
}
