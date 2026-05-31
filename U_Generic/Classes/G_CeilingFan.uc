//=============================================================================
// G_CeilingFan                         11/18/2022 - LiquidOtacon
//=============================================================================
class G_CeilingFan extends Generic;

#exec OBJ LOAD FILE=..\meshes\c_generic.dmx
#exec OBJ LOAD FILE=..\textures\m_generic.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Metal1'
     FragType(1)=Class'dnParticles.dnDebris_Sparks1_Small'
     FragType(2)=Class'dnParticles.dnDebrisMesh_Metal1'
     FragType(3)=Class'dnParticles.dnDebrisMesh_Metal1a'
     SpawnOnDestroyed(0)=(SpawnClass=Class'dnParticles.dnExplosion3_SElec_Spawner2')
     ItemName="Fan"
     bFlammable=False
     CollisionRadius=82.000000
     CollisionHeight=73.000000
     Mesh=DukeMesh'c_generic.ceiling_fan_industrial'
}
