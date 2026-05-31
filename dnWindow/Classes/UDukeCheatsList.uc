//=============================================================================
//  UDukeCheatsList.uc
//  John Pollard, Jaycie Ewald
//=============================================================================
class UDukeCheatsList extends UWindowList;

var string			CheatCommand;
var string			CheatDescription;

var bool			bHidden;

DefaultProperties
{
	bHidden=false
}