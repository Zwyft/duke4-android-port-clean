//=============================================================================
// Z1_Shower_Head. 							Keith Schuler 5/5/99
//                                              LiquidOtacon 11/04/2022
//=============================================================================
class Z1_Shower_Head extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     Health=0
     FragType(0)=None
     Mesh=DukeMesh'c_zone1_vegas.shower_head'
     CollisionRadius=9.000000
     CollisionHeight=6.000000
     bBlockActors=False
     bBlockPlayers=False
}
