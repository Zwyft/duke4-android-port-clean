//=============================================================================
// G_Light_Streetlight.                              LiquidOtacon 10/31/2022
//=================================Created Feb 24th, 1999 - Stephen Cole==
class G_Light_Streetlight extends Generic;

#exec OBJ LOAD FILE=..\meshes\c_generic.dmx
#exec OBJ LOAD FILE=..\textures\m_generic.dtx

DefaultProperties
{
     Mesh=DukeMesh'c_generic.street_light'
     bCollideActors=False
     bCollideWorld=False
     bBlockActors=False
     bBlockPlayers=False
}
