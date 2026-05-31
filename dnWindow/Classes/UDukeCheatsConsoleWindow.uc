//==========================================================================
// 
// FILE:			UDukeCheatsConsoleWindow.uc
// 
// AUTHOR:			Jaycie Ewald
// 
// DESCRIPTION:		Cheats and Debug Commands menu
// 
//==========================================================================
class UDukeCheatsConsoleWindow extends UDukeFramedWindow;

var bool bOpenCloseAnimations;

var float OldParentWidth, OldParentHeight;

function Created() 
{
	Super.Created();
	bSizable = False;
	bStatusBar = True;
	bLeaveOnScreen = True;

	OldParentWidth = ParentWindow.WinWidth;
	OldParentHeight = ParentWindow.WinHeight;

	UDukeCheatsConsoleCW(ClientArea).ConsoleTextArea.Font = F_Normal; // F_Small
	//UDukeCheatsConsoleCW(ClientArea).ConsoleTextArea.VertSB.HideWindow();
	//UDukeCheatsConsoleCW(ClientArea).ConsoleTextArea.bExternalVertSB = true;
	//UDukeCheatsConsoleCW(ClientArea).ConsoleTextArea.VertSB = VertSB;
	//VertSB.ShowWindow();

	SetDimensions();

	SetAcceptsFocus();

	//UDukeCheatsConsoleCW(ClientArea).ConsoleEditControl.EditBox.ActivateWindow( 0, false );
}

function ShowWindow()
{
	Super.ShowWindow();

	if(ParentWindow.WinWidth != OldParentWidth || ParentWindow.WinHeight != OldParentHeight)
	{
		SetDimensions();
		OldParentWidth = ParentWindow.WinWidth;
		OldParentHeight = ParentWindow.WinHeight;
	}
	//UDukeCheatsConsoleCW(ClientArea).ConsoleEditControl.EditBox.ActivateWindow( 0, false );
}

function ShowChildWindows()
{
	Super.ShowChildWindows();

	//VertSB.ShowWindow();
}

function ResolutionChanged(float W, float H)
{
	SetDimensions();
}

function SetDimensions()
{
	SetSize((ParentWindow.WinHeight*0.75)*1.333333333333, ParentWindow.WinHeight*0.75);
	//SetSize(800, 600);
	WinLeft = ParentWindow.WinWidth/2 - WinWidth/2;
	WinTop = ParentWindow.WinHeight/2 - WinHeight/2;
}

function DelayedClose()
{
	Super.DelayedClose();

	if ( Root.bQuickKeyEnable )
	{
		Root.Console.bCloseForSureThisTime = true;
		Root.Console.CloseUWindow();
		Root.Console.bCloseForSureThisTime = false;
	}
}

function BeforePaint(Canvas C, float X, float Y)
{
	//VertSB.WinTop = 52;
	//VertSB.WinLeft = WinWidth - LookAndFeel.SBPosIndicator.W - 26;
	//VertSB.WinWidth = LookAndFeel.SBPosIndicator.W;
	//VertSB.WinHeight = WinHeight - 80;

	//VertSB.SetRange( 0, UDukeCheatsConsoleCW(ClientArea).ConsoleTextArea.Count, UDukeCheatsConsoleCW(ClientArea).ConsoleTextArea.VisibleRows );

	Super(UWindowFramedWindow).BeforePaint( C, X, Y );
}

function Paint(Canvas C, float MouseX, float MouseY)
{
	if (bOpenCloseAnimations == true)
	{
		Super(UWindowFramedWindow).Paint(C, MouseX, MouseY);
	}
	else
	{
		LookAndFeel.FW_DrawWindowFrame( Self, C );
		ShowChildWindows();
	}
}

function AfterPaint(Canvas C, float X, float Y)
{
	if (bOpenCloseAnimations == true)
	{
		Super.AfterPaint(C, X, Y);
	}
}

//==========================================================================================
//	Close
//
//	Called when the window is told to close.
//==========================================================================================
function Close(optional bool bByParent)
{
	if (bOpenCloseAnimations == true)
	{
		Super.Close(bByParent);
	}
	else
	{
		// close client windows
		CloseChildWindows();
		HideChildWindows();
		// close window
		HideWindow();

		Root.Console.ConsoleWindow.DelayedClose();
	}
}

function ScrollUp()
{
	//if ( VertSB != None )
	//	VertSB.Scroll( VertSB.ScrollAmount*6 );
}

function ScrollDown()
{
	//if ( VertSB != None )
	//	VertSB.Scroll( -VertSB.ScrollAmount*6 );
}

DefaultProperties
{
	WindowTitle="ShadesOS Console 2.0 ";
	ClientClass=class'UDukeCheatsConsoleCW';
	bNoOpenSound=true;
	bOpenCloseAnimations=false;
}