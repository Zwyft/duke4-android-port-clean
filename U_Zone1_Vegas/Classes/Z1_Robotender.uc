//=============================================================================
// Z1_Robotender                                   LiquidOtacon 10/30/2022
//=============================================================================
class Z1_Robotender extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Smoke'
     FragType(1)=Class'dnParticles.dnDebris_Sparks1_Small'
     FragType(2)=Class'dnParticles.dnDebris_Metal1'
     FragType(3)=Class'dnParticles.dnDebrisMesh_Metal1'
     FragType(4)=Class'dnParticles.dnDebrisMesh_Metal1a'
     FragType(5)=Class'dnParticles.dnDebrisMesh_Metal1b'
     FragType(6)=Class'dnParticles.dnDebrisMesh_Metal1c'
     DestroyedSound=Sound'a_impact.metal.ImpactMtl07'
     bLandForward=False
     bLandBackwards=False
     bLandLeft=False
     bLandRight=False
     LandFrontCollisionRadius=70.000000
     LandFrontCollisionHeight=78.000000
     LandSideCollisionRadius=70.000000
     LandSideCollisionHeight=78.000000
     bPushable=False
     Grabbable=False
     PlayerViewOffset=(X=0.000000,Y=0.000000,Z=0.000000)
     ItemName="Robo Bartender"
     bFlammable=True
     CollisionRadius=70.000000
     CollisionHeight=78.000000
     Physics=PHYS_Falling
     Mesh=DukeMesh'c_zone1_vegas.Casino.robotender'
}
