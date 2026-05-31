/*-----------------------------------------------------------------------------
	UDukeServerFilterWindow
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class UDukeServerFilterWindow extends UDukeFramedWindow;

function Created() 
{
	Super.Created();

	SetDimensions();
}

function SetDimensions()
{
	SetSize(500, 230);
}

DefaultProperties
{
	ClientClass=class'UDukeServerFilterSC'
	WindowTitle="Filters"
}