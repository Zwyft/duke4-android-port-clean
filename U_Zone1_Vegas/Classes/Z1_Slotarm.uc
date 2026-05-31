//=============================================================================
// Z1_Slotarm.
//===================Created December 15th, 1998 - Stephen Cole
class Z1_Slotarm extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     Mesh=DukeMesh'c_zone1_vegas.slotarm'
     ScaleGlow=2.000000
     AmbientGlow=2
     bCollideActors=False
     bCollideWorld=False
     bBlockActors=False
     bBlockPlayers=False
}
