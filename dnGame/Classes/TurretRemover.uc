//-----------------------------------------------------------
// TurretRemover
// Removes Turrets of any kind from the map - Dark1
//-----------------------------------------------------------

class TurretRemover extends Mutator;

function PostBeginPlay()
{
	local actor A;

	foreach allactors( class'Actor', A )
        if(A != None && A.IsA('ControllableTurret')){
              A.Destroy();
             }
         Super.PostBeginPlay();
}
