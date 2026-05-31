/*-----------------------------------------------------------------------------
	NewLocationTrigger
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class NewLocationTrigger extends Triggers;

var() string LocationName;

function Trigger( actor Other, pawn EventInstigator )
{
	local int i;
	local DukePlayer P;
	
	foreach AllActors( class'DukePlayer', P )
	{	
		DukeHUD(P.MyHUD).RegisterSOSMessage( Level.LocationName, LocationName );
	}
}

DefaultProperties
{
	LocationName="Unnamed Location"
}