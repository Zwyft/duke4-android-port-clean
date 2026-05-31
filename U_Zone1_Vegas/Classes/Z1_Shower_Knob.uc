//=============================================================================
// Z1_Shower_Knob. 							Keith Schuler 5/5/99
//                                               LiquidOtacon 11/04/2022
//=============================================================================
class Z1_Shower_Knob extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=None
     Mesh=DukeMesh'c_zone1_vegas.shower_knob'
     CollisionRadius=4.000000
     CollisionHeight=2.000000
     bBlockActors=False
     bBlockPlayers=False
     Health=0
}
