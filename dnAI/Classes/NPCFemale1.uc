//=============================================================================
// NPCFemale1   Edited by _w4s9
// Changelog;
//      9/25/2022 - File Edited to support the new EDFSpeechCoordinator
//=============================================================================
class NPCFemale1 extends NPC;

// divide frame you want by # of frames
#exec OBJ LOAD FILE=..\meshes\c_characters.dmx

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
	myVoiceType=VoiceHumanFemale
	Accessories(0)=Class'dnMountables.M_HairLong'
	SoundSyncScale_Jaw=0.450000
	SoundSyncScale_MouthCorner=0.095000
	SoundSyncScale_Lip_U=0.700000
	SoundSyncScale_Lip_L=0.450000
	Mesh=DukeMesh'c_characters.NPC_F_civilian1'
}
