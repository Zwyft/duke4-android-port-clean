//=============================================================================
// G_Firewood_Pile 						June 19th, 2022 - meowsandstuff
//=============================================================================
class G_Firewood_Pile extends Generic;

#exec OBJ LOAD FILE=..\meshes\c_generic.dmx
#exec OBJ LOAD FILE=..\textures\m_generic.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Wood1'
     FragType(1)=Class'dnParticles.dnDebris_Smoke'
     FragType(2)=Class'dnParticles.dnDebrisMesh_Wood1'
     FragType(3)=Class'dnParticles.dnDebrisMesh_Wood1a'
     FragType(4)=Class'dnParticles.dnDebrisMesh_Wood1b'
     SpawnOnHit=Class'dnParticles.dnBulletFX_WoodSpawner'
     bPushable=False
     Grabbable=False
     PlayerViewOffset=(X=-0.625000,Y=0.750000,Z=1.000000)
     ItemName="Pile of Firewood"
	 DrawScale=0.8
     bFlammable=True
     CollisionRadius=19.000000
     CollisionHeight=24.000000
     Physics=PHYS_None
     Mesh=DukeMesh'c_zone1_vegas.penthouse.woodenlogs'
}
