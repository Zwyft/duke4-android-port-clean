/*-----------------------------------------------------------------------------
	dnExplosion_MultiBomb
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class dnExplosion_MultiBomb extends dnExplosion1;

#exec OBJ LOAD FILE=..\Textures\t_generic.dtx
#exec OBJ LOAD FILE=..\Textures\t_explosionFx.dtx
#exec OBJ LOAD FILE=..\sounds\a_impact.dfx

DefaultProperties
{
	 AdditionalSpawn(4)=(SpawnClass=Class'dnParticles.dnDecal_BlastMark2')
}
