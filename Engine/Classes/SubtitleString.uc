class SubtitleString extends LocalMessage;

static function string AssembleString(
	HUD MyHUD,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional String MessageString
	)
{
	if ( RelatedPRI_1.bSquelch )
		return "";
	
	if ( RelatedPRI_1 == None )
		return "";
	
	if ( RelatedPRI_1.PlayerName == "" )
		return "";
	
	return RelatedPRI_1.PlayerName$": "@MessageString;
}

static function float GetOffset(int Switch, float YL, float ClipY )
{
	return Default.YPos/768 * ClipY;
}

DefaultProperties
{
	
    bBeep=false
	Lifetime=3

	DrawColor=(R=0,G=128,B=255)
	bCenter=true
	FontSize=2
	YPos=255
}