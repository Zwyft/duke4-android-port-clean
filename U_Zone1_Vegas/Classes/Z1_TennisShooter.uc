//=============================================================================
// Z1_TennisShooter.						Keith Schuler 5/10/99
//                                               LiquidOtacon 11/04/2022
//=============================================================================
class Z1_TennisShooter extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType=None
     IdleAnimations(0)=tennis_shoot
     Mesh=DukeMesh'c_zone1_vegas.tennis_shooter'
     CollisionHeight=20.000000
     Health=0
}
