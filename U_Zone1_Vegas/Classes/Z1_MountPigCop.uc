//=============================================================================
// Z1_MountPigCop                                   LiquidOtacon 10/31/2022
//=============================================================================
class Z1_MountPigCop extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

// AllenB

DefaultProperties
{
     FragBaseScale=0.500000
     Mesh=DukeMesh'c_zone1_vegas.Studio.pigmount'
     CollisionRadius=10.000000
     CollisionHeight=12.000000
}
