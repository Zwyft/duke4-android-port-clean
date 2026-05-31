//=============================================================================
// Turret_Cannon_Mark.
//   =============================================================================

// Cole

class Turret_Cannon_Mark extends dnDecal;

#exec OBJ LOAD FILE=..\Textures\t_generic.dtx

DefaultProperties
{
     Decals(0)=Texture't_generic.blastmarks.blastmarks3RC'
     BehaviorArgument=2.000000
     Behavior=DB_DestroyNotVisibleForArgumentSeconds
     DrawScale=0.100000
}
