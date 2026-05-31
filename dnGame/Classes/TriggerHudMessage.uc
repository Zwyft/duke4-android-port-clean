//=============================================================================
// TriggerHudMessage.
//=============================================================================
class TriggerHudMessage extends Triggers;

var() string PreKey,PostKey;
var() bool bCanTouchTrigger;
var Pawn myInstigator;
function Trigger( actor Other, pawn EventInstigator )
{
 if(EventInstigator.IsA('PlayerPawn'))
	{
		myInstigator = EventInstigator;
		DukePlayer(EventInstigator).RecieveHudPrompt(PreKey,PostKey);
		SetCallbackTimer(5.0,false,'KillLeString');
	}
}

function Touch( actor Other )
{
	 if(Other.IsA('PlayerPawn'))
	{
		Trigger(Other,Other.Instigator);
	}
}

simulated function KillLeString()
{
	DukePlayer(myInstigator).RecieveHudPrompt(PreKey,PostKey);
	DukePlayer(myInstigator).StopDrawHudPrompt();
}
DefaultProperties
{
     PreKey="Press"
     PostKey="To do the thing"
}
