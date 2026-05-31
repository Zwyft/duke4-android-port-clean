//=============================================================================
// EDFFreezer
// Edited by: Futuretime23
// Edited on: 10/6/2022
//
// I'M AFRAID MY CONDITION HAS LEFT ME COLD TO YOUR PLEAS OF MERCY
//
// Changelog;
//		10/25/2022 - Switched base class from HumanNPC to EDFGrunt, added appropriate default values
//=============================================================================
class EDFFreezer extends EDFGrunts;

#exec OBJ LOAD FILE=..\Meshes\c_characters.dmx

DefaultProperties
{
	EgoKillValue=8
	Mesh=DukeMesh'c_characters.EDF_freezer'
	WeaponInfo(0)=(WeaponClass="dnGame.Freezer",PrimaryAmmoCount=500,altAmmoCount=50)
	Health=50
	BaseEyeHeight=27.000000
	EyeHeight=27.000000
	GroundSpeed=420.000000
	bIsHuman=True
	CollisionRadius=17.000000
	CollisionHeight=39.000000
	bAggressiveToPlayer=true
	bVisiblySnatched=false
	bRandomFace=false
}
