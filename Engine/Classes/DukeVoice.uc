//=============================================================================
// DukeVoice
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 3/27/2023
//
// Changelog:
//     3/27/2023 -  Fixed voice subtitles for multiplayer
//=============================================================================
class DukeVoice extends Info;

function DukeSay( sound Phrase, optional float fPitch )
{
	local float Pitch;

	// hacky method for 'default value' -x
	if ( fPitch == 0.0 )
		fPitch = 1.0;

	if ( Owner.DrawScale < 0.5 )
		Pitch = 1.5 * fPitch;
	else
		Pitch = 1.0 * fPitch;

	if ( Level.NetMode == NM_Standalone )
	{
		PlayOwnedSound( Phrase, SLOT_Talk,,,, Pitch, true );
		PlayOwnedSound( Phrase, SLOT_Ambient,,,, Pitch, true );
		PlayOwnedSound( Phrase, SLOT_Interface,,,, Pitch, true );

		// Add a subtitle for it
		BroadcastMessage( Localize( "DukePlayer", string( Phrase ), "LevelMessages" ), false, 'SaySub' );
	}
	else
	{
		if ( PlayerPawn( Owner ) != None )
		{
			// Need to propogate this to everyone
			Owner.PlaySound( Phrase, SLOT_Talk,,,, Pitch, true );
		}
	}
}

DefaultProperties
{
	RemoteRole=ROLE_None
}