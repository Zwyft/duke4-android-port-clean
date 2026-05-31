//=============================================================================
// TriggerVoice
// Edited by: Krispy
// Edited on: 3/11/2023
//
// Changelog:
//	   3/11/2023  - Added TriggerVoice for scriptable Duke voicelines
//=============================================================================
class TriggerVoice extends Triggers;

var () struct STriggerVoicePack
{
	var () int		VoiceIndex;			// The index of array to play the voice line.
	var () bool		bRandomVoiceLine;	// Should the voice lines index be random?
	var () int		VoiceMax;			// If bRandomVoiceLine is true, set the max value for the array.
} TriggerVoicePack;

var () enum ETriggerAction	// How the trigger acts
{
	TRIGGER_ONCE,
	TRIGGER_REPEAT,
} TriggerAction;


function Trigger( actor Other, pawn EventInstigator )
{
	local DukePlayer A;

	if ( ( TriggerAction == TRIGGER_ONCE ) && ( !bCollideActors ) )
		return;

	foreach AllActors( class'DukePlayer', A )
	{		
		if ( ( TriggerAction == TRIGGER_ONCE ) )
			A.DukeVoice.DukeSay( Pawn( Owner ).PlayerReplicationInfo.VoiceType.default.ScriptedVoiceLine[TriggerVoicePack.VoiceIndex] );
		else
		{
			if ( TriggerVoicePack.bRandomVoiceLine )
				A.DukeVoice.DukeSay( Pawn( Owner ).PlayerReplicationInfo.VoiceType.default.ScriptedVoiceLine[Rand(TriggerVoicePack.VoiceMax)] );
			else
				A.DukeVoice.DukeSay( Pawn( Owner ).PlayerReplicationInfo.VoiceType.default.ScriptedVoiceLine[TriggerVoicePack.VoiceIndex] );
		}
	}

	// Ignore future touches/triggers.
	if (( TriggerAction == TRIGGER_ONCE ) )
		SetCollision ( False );
}

DefaultProperties
{
	Texture=Texture'Engine.S_Trigger'
}