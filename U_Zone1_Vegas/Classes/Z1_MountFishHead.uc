//=============================================================================
// Z1_MountFishHead                                   LiquidOtacon 10/30/2022
//=============================================================================
class Z1_MountFishHead extends Zone1_Vegas;

     #exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
     #exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     Mesh=DukeMesh'c_zone1_vegas.study.fishheadmount'
     CollisionRadius=10.000000
     CollisionHeight=20.000000
}
