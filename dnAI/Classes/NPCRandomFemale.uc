//=============================================================================
// NPCRandomFemale   Created by LiquidOtacon
//=============================================================================
class NPCRandomFemale extends NPC;

function PostBeginPlay()
{
	SetupRandomNPC();
	Super.PostBeginPlay();
}

function SetRandomNPCHead()
{
	local float Decision;

	Decision = Rand( 2 );

	Switch( Decision )
	{
		Case 0:
			MultiSkins[ 0 ] = texture'FemaleHead1RC';
			break;
		Case 1:
			MultiSkins[ 0 ] = texture'FemaleHead1RC_Old1';
			break;
		Case 2:
			MultiSkins[ 0 ] = texture'FemaleHead1RC_Old1';
	}
}

function SetRandomNPCClothes()
{
	local float Decision;

	Decision = Rand( 5 );

	Switch( Decision )
	{
		Case 0:
			MultiSkins[ 1 ] = texture'FemaleDress1BRC_5';
			MultiSkins[ 2 ] = texture'FemaleDress1BRC2_5';
			break;
		Case 1:
			MultiSkins[ 1 ] = texture'FemaleDress1ARC';
			MultiSkins[ 2 ] = texture'FemaleDress1BRC';
			break;
		Case 2:
			MultiSkins[ 1 ] = texture'FemaleDress1BRC_1';
			MultiSkins[ 2 ] = texture'FemaleDress1BRC2_1';
			break;
		Case 3:
			MultiSkins[ 1 ] = texture'FemaleDress1BRC_2';
			MultiSkins[ 2 ] = texture'FemaleDress1BRC2_2';
			break;
		Case 4:
			MultiSkins[ 1 ] = texture'FemaleDress1bRC_3';
			MultiSkins[ 2 ] = texture'FemaleDress1bRC2_3';
			break;
		Case 5:
			MultiSkins[ 1 ] = texture'FemaleDress1BRC_4';
			MultiSkins[ 2 ] = texture'FemaleDress1BRC2_4';
			break;
	}
}

function SetRandomHair()
{
	local float Decision;

	Decision = Rand( 3 );
	Switch( Decision )
	{
		Case 0:
			Accessories[0] = Class'dnMountables.M_HairLong';
			break;
		Case 1:
			Accessories[0] = Class'dnMountables.M_Hairbob';
			break;
		Case 2:
			Accessories[0] = Class'dnMountables.M_DarkHairLong';
			break;
		Case 3:
			Accessories[0] = Class'dnMountables.M_HairPigtails';
			break;
	}
}

function SetupRandomNPC()
{
	local int Decision;

	Decision = Rand( 1 );
	Switch( Decision )
	{
		Case 0:
            Mesh=DukeMesh'c_characters.NPC_F_civilian1';
            SoundSyncScale_Jaw=0.450000;
            SoundSyncScale_MouthCorner=0.095000;
            SoundSyncScale_Lip_U=0.700000;
            SoundSyncScale_Lip_L=0.450000;
			SetRandomNPCHead();
			SetRandomNPCClothes();
			SetRandomHair();
			break;
	}
}

DefaultProperties
{
	myVoiceType=VoiceHumanFemale
	Mesh=DukeMesh'c_characters.NPC_F_civilian1'
}
