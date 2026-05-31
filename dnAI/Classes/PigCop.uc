//=============================================================================
// PigCop.uc
// Edited by: LiquidOtacon w/Assistance from Futuretime23
// Edited on: 10/23/2022
//
// Changelog;
//      9/21/2022 - Restored base values from leak PigCop to restore function
//      9/26/2022 - Extends from EDFGrunts and updated to work with SpeechCord
//		10/23/2022 - Now extends off Grunt and properly uses a shotgun.
//				   - Added HD DN3D sounds from the DN3D HD Sounds pack.
//				   - Uses tentacle attacks as a placeholder melee attack.
//=============================================================================
class PigCop extends EDFGrunts;

#exec OBJ LOAD FILE=..\Meshes\c_characters.dmx

DefaultProperties
{
	EgoKillValue=8
	bRandomFace=False
    myVoiceType=VoicePig
	bIdleChatter=False
    Mesh=DukeMesh'c_characters.PigCop'
    WeaponInfo(0)=(WeaponClass="dnGame.shotgun",PrimaryAmmoCount=500,altAmmoCount=00)
    Health=100
    bIsHuman=False
    bSnatched=False
	bVisiblySnatched=False
	bFlammable=True
	ImmolationClass="dnGame.dnPawnImmolation"
	ShrinkClass="dnGame.dnPawnShrink"
	FreezeClass="dnGame.dnPawnFreeze"
}