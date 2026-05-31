//=============================================================================
// Z1_LeatherSuitcase_Cash					11/18/2022 - LiquidOtacon
//=============================================================================
class Z1_LeatherSuitcase_Cash extends Z1_LeatherSuitcase;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     Mesh=DukeMesh'c_zone1_vegas.hotel.leather_suitcase_3'
     SpawnOnDestroyed(0)=(SpawnClass=Class'dnGame.DollarWad_Hundred')
}
