//=============================================================================
// Z1_ToiletHeadLid.                               LiquidOtacon 10/31/2022
//=============================================================================
class Z1_ToiletHeadLid extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx
// Keith Schuler 2/23/99

DefaultProperties
{
     FragType=None
     Mesh=DukeMesh'c_zone1_vegas.toilet_head_top'
     CollisionRadius=14.000000
     CollisionHeight=12.000000
     Health=0
}
