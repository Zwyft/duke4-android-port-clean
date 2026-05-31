//=============================================================================
// Z5_PC_Powercord. 						November 10th, 2000 - Charlie Wiederhold
//=============================================================================
class Z5_PC_Powercord extends Zone5_Area51;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     HealthPrefab=HEALTH_NeverBreak
     bNotTargetable=True
     bTakeMomentum=False
     CollisionRadius=130.000000
     CollisionHeight=14.000000
     bCollideWorld=False
     bBlockActors=False
     bBlockPlayers=False
     bProjTarget=True
     Mesh=DukeMesh'c_zone5_area51.PC_Powercord'
}
