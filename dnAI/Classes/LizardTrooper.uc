//=============================================================================
// LizardTrooper.uc
// Edited by: LiquidOtacon w/Assistance from Futuretime23
// Edited on: 10/13/2022
//
// Changelog;
//      9/21/2022 - Changed extension from Grunt to remove EDF Voice, Copied 
//					default properties from EDFGrunt as LizardTrooper was known 
//					to work with this configuration. Changed default weapon to 
//					Pistol.
//      9/26/2022 - Revert extension from Grunt to EDFGrunts.
//				  - Added Support for EDFSpeechCoordinator
//		10/25/2022 - Increased health from 35 to 55, added Immolation, Shrink, and Freeze classes
//=============================================================================
class LizardTrooper extends EDFGrunts;

#exec OBJ LOAD FILE=..\meshes\c_characters.dmx

DefaultProperties
{
	Health=55
	bRandomFace=false
	myVoiceType=VoiceAlien
	Mesh=DukeMesh'c_characters.alien_Liztrooper'
	EgoKillValue=8
    WeaponInfo(0)=(WeaponClass="dnGame.Pistol",PrimaryAmmoCount=999,altAmmoCount=00)
    bIsHuman=false
    bSnatched=false
	bVisiblySnatched=false
	bFlammable=true
	ImmolationClass="dnGame.dnPawnImmolation"
	ShrinkClass="dnGame.dnPawnShrink"
	FreezeClass="dnGame.dnPawnFreeze"
}