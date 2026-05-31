//=============================================================================
// Z1_Sharktooth.						Keith Schuler 5/5/99
//   Re-enabled by Daniel & LiquidOtacon
//=============================================================================
class Z1_Sharktooth extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType=None
     Mesh=DukeMesh'c_zone1_vegas.shark_tooth'
     CollisionRadius=2.000000
     CollisionHeight=1.000000
     bBlockActors=False
     bBlockPlayers=False
     Health=0
}
