//=============================================================================
// Z1_AquariumSeaweed1                            LiquidOtacon 10/30/2022
//=============================================================================
class Z1_AquariumSeaweed1 extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

// Keith Schuler 2/23/99

DefaultProperties
{
     FragType=None
     IdleAnimations(0)=sea_breeze
     IdleAnimations(1)=sea_breeze
     IdleAnimations(2)=sea_breeze
     IdleAnimations(3)=sea_breeze
     IdleAnimations(4)=sea_breeze
     IdleAnimations(5)=sea_breeze
     IdleAnimations(6)=sea_breeze
     IdleAnimations(7)=sea_breeze
     Mesh=DukeMesh'c_zone1_vegas.buffet.seaweed1'
     CollisionRadius=4.000000
     CollisionHeight=22.000000
     DrawScale=1.0
     bBlockActors=False
     bBlockPlayers=False
     Health=0
}
