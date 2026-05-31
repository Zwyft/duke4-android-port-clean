/*-----------------------------------------------------------------------------
	SOSMessageTrigger - for all your informative needs!
	Author: W4S9
-----------------------------------------------------------------------------*/
class SOSMessageTrigger extends Triggers;

var() string ObjMsg1, ObjMsg2; //basically stolen from the ObjectiveTrigger only with customizability!
var bool Touched;
function Touch( actor Other)
{
	local int i;
	local DukePlayer P;
	if(Other.IsA('PlayerPawn') &&!Touched)
	{
		foreach AllActors( class'DukePlayer', P )
		{
			DukeHUD(P.MyHUD).RegisterSOSMessage(ObjMsg1, ObjMsg2);
		}
	Touched = true;
	}
}

DefaultProperties
{
	ObjMsg1="SOS Memory Event"
	ObjMsg2="Objectives list updated..."
}