/*-----------------------------------------------------------------------------
	UDukeNewGameWindow
	Author: John Pollard
-----------------------------------------------------------------------------*/
class UDukeNewGameWindow extends UDukeFramedWindow;

var bool bLocked;

function Created() 
{
	Super.Created();

	SetDimensions();
}

function Close( optional bool bByParent )
{
	if ( bLocked )
		return;
	Super.Close( bByParent );
}

function SetDimensions()
{
	//SetSize((ParentWindow.WinHeight*0.75)*1.333333333333, ParentWindow.WinHeight*0.75);
	SetSize(450, 403);
	//WinLeft = ParentWindow.WinWidth/2 - WinWidth/2;
	//WinTop = ParentWindow.WinHeight/2 - WinHeight/2;
}

DefaultProperties
{
	ClientClass=class'UDukeNewGameWindowSC'
	WindowTitle="New Game Selection"
}