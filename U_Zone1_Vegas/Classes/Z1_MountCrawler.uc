//=============================================================================
// Z1_MountCrawler                                   LiquidOtacon 10/30/2022
//=============================================================================
class Z1_MountCrawler extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
Mesh=DukeMesh'c_zone1_vegas.study.crawlermount'
CollisionRadius=10.000000
CollisionHeight=20.000000
}