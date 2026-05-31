/*-----------------------------------------------------------------------------
	UDukeCreateMultiWindow
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class UDukeCreateMultiWindow extends UDukeFramedWindow;

var UDukeEmbeddedClient ScrollClient;

function BeforePaint( Canvas C, float X, float Y )
{
	local float ClientHeight;
	local Region ClientAreaRegion;

	if ( ScrollClient != None )
	{
		ClientAreaRegion = LookAndFeel.FW_GetClientArea( Self );
		ClientHeight = ScrollClient.ClientArea.DesiredHeight;

		bShowVertSB = ClientHeight > ScrollClient.WinHeight;

		if ( bShowVertSB && !bPlayingSmack )
		{
			if ( !VertSB.bWindowVisible )
				VertSB.ShowWindow();
			VertSB.WinTop = ClientAreaRegion.Y;
			VertSB.WinLeft = WinWidth - LookAndFeel.SBPosIndicator.W - 25;
			VertSB.WinWidth = LookAndFeel.SBPosIndicator.W;
			VertSB.WinHeight = ClientAreaRegion.H;

			VertSB.SetRange( 0, ClientHeight, VertSB.WinHeight, 10 );
		}
		else
		{
			VertSB.HideWindow();
			VertSB.Pos = 0;
		}

		ScrollClient.ClientArea.WinTop = -VertSB.Pos;
	}

	Super(UWindowFramedWindow).BeforePaint( C, X, Y );
}

function Resized()
{
	Super.Resized();

	//SetSize( Min( Root.WinWidth-50, 600 ), Min( Root.WinHeight-50, 425 ) );
	SetSize( Min( Root.WinWidth-50, 620 ), Min( Root.WinHeight-50, 535 ) );
	
	//WinLeft = ( Root.WinWidth - WinWidth ) / 2;
	//WinTop  = ( Root.WinHeight - WinHeight ) / 2;
	//WinTop  = ( Root.WinHeight - WinHeight ) / 2 - 50;
}

DefaultProperties
{
	ClientClass=class'UDukeCreateMultiSC'
	WindowTitle="Create Multiplayer Game "
}