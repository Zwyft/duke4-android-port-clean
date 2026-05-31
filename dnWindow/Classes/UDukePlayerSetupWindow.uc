/*-----------------------------------------------------------------------------
	UDukePlayerSetupWindow
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class UDukePlayerSetupWindow extends UDukeFramedWindow;

function Resized()
{
	Super.Resized();

	SetSize( Min( Root.WinWidth-50, 1050 ), Min( Root.WinHeight-50, 925 ) );
	
	WinLeft = ( Root.WinWidth - WinWidth ) / 2;
	WinTop  = ( Root.WinHeight - WinHeight ) / 2;
}

DefaultProperties
{
	ClientClass=class'UDukePlayerSetupTopSC'
	WindowTitle="Player Setup"
}