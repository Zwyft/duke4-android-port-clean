/*-----------------------------------------------------------------------------
	hudTrigger
	Author: hetsen
-----------------------------------------------------------------------------*/
class hudTrigger extends Triggers;

var() bool								bTriggerOnTouch;
var() bool								bTriggerOnUnTouch;
var() bool								bUseSinglePlayer;
var() bool                              bHideTheHUD;
var() bool								bHideTheTitleAnim;

function Touch( Actor Other )
{
	if ( bTriggerOnTouch )
		Trigger( Other, Pawn(Other) );
}

function UnTouch( Actor Other )
{
	if ( bTriggerOnUnTouch )
		Trigger( Other, Pawn(Other) );
}

function Trigger( Actor Other, Pawn EventInstigator )
{
	local DukePlayer DukeOther;
	local SoftParticleSystem FakeRain;
	local Pawn P;

    bool(ConsoleCommand("SET DukeHUD bHideHUD "$bHideTheHUD));
	bool(ConsoleCommand("SET DukeHUD bHideLevelTitleAnim "$bHideTheTitleAnim));

	if ( (EventInstigator != None) && EventInstigator.IsA('DukePlayer') )
		DukeOther = DukePlayer(EventInstigator);

	if ( bUseSinglePlayer )
	{
		for ( P=Level.PawnList; P != None; P = P.NextPawn )
		{
			if ( P.IsA('DukePlayer') )
				DukeOther = DukePlayer(P);
		}
	}

	if ( DukeOther == None )
		return;

}

DefaultProperties
{
	bTriggerOnTouch=true
	bTriggerOnUnTouch=false
}