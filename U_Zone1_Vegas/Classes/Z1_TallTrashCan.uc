//=============================================================================
// Z1_TallTrashCan                                      LiquidOtacon 10/30/22
//=============================================================================
class Z1_TallTrashCan extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Paper1'
     FragType(1)=Class'dnParticles.dnDebris_Metal1_Small'
     FragType(3)=Class'dnParticles.dnDebris_SmokeSubtle'
     FragType(4)=Class'dnParticles.dnDebrisMesh_Metal1'
     FragType(5)=Class'dnParticles.dnDebrisMesh_Metal1a'
     FragBaseScale=0.400000
     SpawnOnHit=Class'dnParticles.dnBulletFX_FabricSpawner'
     MassPrefab=MASS_Light
     bLandForward=True
     bLandBackwards=True
     bLandLeft=True
     bLandRight=True
     LandFrontCollisionRadius=8.000000
     LandFrontCollisionHeight=14.000000
     LandSideCollisionRadius=20.000000
     LandSideCollisionHeight=7.500000
     bPushable=True
     Grabbable=True
     PlayerViewOffset=(X=-0.500000,Y=-0.500000,Z=-0.250000)
     BobDamping=0.900000
     ItemName="Trashcan"
     bFlammable=True
     CollisionRadius=8.000000
     CollisionHeight=14.000000
     Physics=PHYS_Falling
     Mesh=DukeMesh'c_zone1_vegas.brothelbathroom.talltrashcan1'
}
