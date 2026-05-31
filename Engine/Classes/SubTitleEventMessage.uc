class SubTitleEventMessage extends LocalMessage;

static function float GetOffset(int Switch, float YL, float ClipY )
{
	return Default.YPos/768 * ClipY;
}

DefaultProperties
{
	DrawColor=(R=0,G=0,B=255)
}
