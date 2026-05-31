//=============================================================================
// NPCRandomSnatchedFemale   Created by LiquidOtacon 11/15/2022
//=============================================================================
class NPCRandomSnatchedFemale extends NPCRandomFemale;

function PostBeginPlay()
{
	if( bVisiblySnatched )
	{
		MultiSkins[ 0 ] = texture'm_characters.FemaleHeadSnAh1dRC';
		MultiSkins[ 3 ] = texture'm_characters.FemalePartSnAh1ADRC';
		MultiSkins[ 4 ] = texture'm_characters.FemalePartSnAh1bdRC';
	}
	Super.PostBeginPlay();
}

DefaultProperties
{
	myVoiceType=VoiceSnatched
	bAggressiveToPlayer=True
	bVisiblySnatched=True
	bSnatched=True
}
