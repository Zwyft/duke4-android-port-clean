//=============================================================================
// Z1_Weights1.     Created by: Keith Schuler 2/23/99     
//                  Edited By:  LiquidOtacon 5/18/2023
//=============================================================================
class Z1_Weights1 extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_generic.dmx
#exec OBJ LOAD FILE=..\textures\m_generic.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Metal1'
     FragType(1)=Class'dnParticles.dnDebrisMesh_Metal1'
     Mesh=DukeMesh'c_generic.weight_room_stuff.weights1'
     CollisionRadius=36.000000
     CollisionHeight=13.000000
     Health=200
     ItemName="Barbell"
}
