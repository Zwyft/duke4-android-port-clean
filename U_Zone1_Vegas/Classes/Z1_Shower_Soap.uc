//=============================================================================
// Z1_Shower_Soap.						Keith Schuler 5/10/99
//                                Re-enabled by Daniel & LiquidOtacon 10/30/22
//=============================================================================
class Z1_Shower_Soap extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     Mesh=DukeMesh'c_zone1_vegas.penthouse.shower_soap'
     CollisionRadius=2.000000
     CollisionHeight=19.000000
     bBlockActors=False
     bBlockPlayers=False
}
