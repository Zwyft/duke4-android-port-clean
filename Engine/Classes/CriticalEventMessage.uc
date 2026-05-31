class CriticalEventMessage extends LocalMessage;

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
	return (Default.YPos/768.0) * ClipY;
}

DefaultProperties
{
	bBeep=true
	Lifetime=3

	DrawColor=(R=0,G=128,B=255)
	bCenter=true
	FontSize=1
	YPos=196
}
