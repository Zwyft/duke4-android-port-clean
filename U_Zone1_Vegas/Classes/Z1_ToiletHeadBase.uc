//=============================================================================
// Z1_ToiletHeadBase.                               LiquidOtacon 10/31/2022
//=============================================================================
class Z1_ToiletHeadBase extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx
// Keith Schuler 2/23/99

DefaultProperties
{
     FragType=None
     Mesh=DukeMesh'c_zone1_vegas.toilet_head'
     CollisionRadius=20.000000
     CollisionHeight=10.000000
     Health=0
}
