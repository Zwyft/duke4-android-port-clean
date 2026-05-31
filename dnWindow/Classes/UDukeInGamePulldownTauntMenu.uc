/*-----------------------------------------------------------------------------
	UDukeInGamePulldownTauntMenu
	Author: Scott Alden
-----------------------------------------------------------------------------*/

class UDukeInGamePulldownTauntMenu extends UWindowPulldownMenu;

var UWindowPulldownMenuItem  Taunts[32];
var int NumTaunts;

//=============================================================================
//Created
//=============================================================================
function Created()
{
	Super.Created();
}

//=============================================================================
//AddTaunts
//=============================================================================
function AddTaunts( int Start, int End, class<dnVoicePack> VoicePack )
{
	local int i;

	Clear();

	if ( GetPlayerOwner().PlayerReplicationInfo == None )
		return;

	VoicePack = class<dnVoicePack>( GetPlayerOwner().PlayerReplicationInfo.VoiceType );
	
	if ( VoicePack == None )
		return;

	NumTaunts = VoicePack.default.NumTaunts;

	for ( i=Start; i<End; i++ )
	{
		if ( i >= 32 )
			break;

		if ( VoicePack.static.GetTauntString(i) != "" )
		{
			Taunts[i]       = AddMenuItem( VoicePack.static.GetTauntString(i), None );
			Taunts[i].Index = i;
		}
	}
}

//=============================================================================
//ExecuteItem
//=============================================================================
function ExecuteItem( UWindowPulldownMenuItem Item )
{
	GetPlayerOwner().Speech( 3, Item.Index, -1 ); // 3 = taunt
	Super.ExecuteItem( Item );
}

//=============================================================================
//CloseUp
//=============================================================================
function CloseUp( bool bByParent )
{
	Super.CloseUp( bByParent );
	HideWindow();
}

//=============================================================================
//ShowWindow
//=============================================================================
function ShowWindow()
{
	Selected = None;
	Super.ShowWindow();
}

//=============================================================================
//DefaultProperties
//=============================================================================
DefaultProperties
{
	bCloseOnExecute=false
}