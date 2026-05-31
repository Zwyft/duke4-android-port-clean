/*-----------------------------------------------------------------------------
	dnSubtitleSfxMessage
	Author: yo mama
-----------------------------------------------------------------------------*/
class dnSubtitleSfxMessage extends LocalMessage;

static function string AssembleString(
	HUD MyHUD,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional String MessageString
	)
{

    return MessageString;
}

static function float GetOffset(int Switch, float YL, float ClipY )
{
	//return (Default.YPos/768.0) * ClipY + 2*YL;
	return Default.YPos;
}

DefaultProperties
{
	DrawColor=(R=255,G=100,B=0)
	Lifetime=4
	bSub=true
	bCenter=true
	FontSize=0
	YPos=0
}