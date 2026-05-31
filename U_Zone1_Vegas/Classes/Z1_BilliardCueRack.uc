//=============================================================================
// Z1_BilliardCueRack.
//=============================================== Keith Schuler 4/15/99
class Z1_BilliardCueRack extends Zone1_Vegas;

#exec OBJ LOAD FILE=..\meshes\c_zone1_vegas.dmx
#exec OBJ LOAD FILE=..\textures\m_zone1_vegas.dtx

DefaultProperties
{
     FragType(0)=Class'dnParticles.dnDebris_Wood1'
     FragType(1)=Class'dnParticles.dnDebrisMesh_Wood1'
     FragType(2)=Class'dnParticles.dnDebrisMesh_Wood1a'
     FragType(3)=Class'dnParticles.dnDebrisMesh_Wood1b'
     FragType(4)=Class'dnParticles.dnDebrisMesh_Wood1b'
     DestroyedSound=Sound'a_impact.wood.ImpactWood42'
     CollisionRadius=10.000000
     CollisionHeight=33.000000
     ItemName="Cue Rack"
     Mesh=DukeMesh'c_zone1_vegas.billiards_rack'
}
