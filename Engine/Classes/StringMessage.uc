class StringMessage extends LocalMessage;

static function string AssembleString(
	HUD MyHUD,
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional String MessageString
	)
{
	return MessageString;
}

DefaultProperties
{
	DrawColor=(R=255,G=255,B=255)
}