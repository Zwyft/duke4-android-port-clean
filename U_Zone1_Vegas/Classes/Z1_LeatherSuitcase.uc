//=============================================================================
// Z1_LeatherSuitcase					11/18/2022 - LiquidOtacon
//=============================================================================
class Z1_LeatherSuitcase extends Zone1_Vegas;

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
     DrawScale=0.500000
     bPushable=True
     ItemName="Leather Suitcase"
     bFlammable=True
     CollisionRadius=29.000000
     CollisionHeight=26.000000
     Physics=PHYS_Falling
     Mesh=DukeMesh'c_zone1_vegas.hotel.leather_suitcase_2'
}
