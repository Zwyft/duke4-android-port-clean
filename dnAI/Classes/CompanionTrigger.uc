//=============================================================================
// CompanionTrigger.
//=============================================================================
class CompanionTrigger extends Trigger;

function Trigger( actor Other, pawn EventInstigator )
{
	local Grunt A;
	local int i;
		
	// Validate Event.
	if( Event != '' ) 
		// Destroy all actors with matching triggers 
		foreach AllActors( class 'Grunt', A, Event )	
		{		
				if(A.bCompanion)
				A.GotoState('Following');
		}
	// EventInstigator Gets A fancy hud prompt
	}