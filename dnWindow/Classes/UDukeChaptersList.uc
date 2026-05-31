//=============================================================================
//  UDukeChapterslist.uc
//	John Pollard, Jaycie Ewald
//=============================================================================
class UDukeChapterslist extends UWindowList;

var string			MapFileName, ChapterTitle, MapTitle;

var bool			bHidden;

DefaultProperties
{
	bHidden=false
}