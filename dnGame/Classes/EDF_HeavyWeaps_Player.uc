//=============================================================================
// EDF_HeavyWeaps_Player
// Created by:
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added MiniGun & Added missing properties &
//				  & uses Oild and Sparks
//=============================================================================
class EDF_HeavyWeaps_Player extends DukePlayer;

function AddDefaultInventory()
{	
	local Inventory			Inv;
	local Weapon			Weap;
	local Inventory			InventoryItem;
	local class<Weapon>		WeaponClass;
	local class<Inventory>	InvClass;

	// MiniGun
	WeaponClass = class<Weapon>(DynamicLoadObject( "dnGame.MiniGun", class'Class' ));
	Level.Game.GiveWeaponTo( self, WeaponClass, true );
	Weap = Weapon(FindInventoryType( WeaponClass ));
	if ( Weap != None )
		Weap.AmmoType.ModeAmount[0] = Weap.AmmoType.MaxAmmo[0];

	// Night Vision
	InvClass = class<Inventory>(DynamicLoadObject( "dnGame.Upgrade_NightVision", class'Class' ));
	InventoryItem = FindInventoryType( InvClass );
	if ( InventoryItem == None )
	{
		InventoryItem = spawn( InvClass );
		InventoryItem.GiveTo( self );
	}

	// Zoom 
	InvClass = class<Inventory>(DynamicLoadObject( "dnGame.Upgrade_ZoomMode", class'Class' ));
	InventoryItem = FindInventoryType( InvClass );
	if ( InventoryItem == None )
	{
		InventoryItem = spawn( InvClass );
		InventoryItem.GiveTo( self );
	}
}

DefaultProperties
{
	CarcassType=Class'RobotPawnCarcass'

	Mesh=c_characters.EDF_HeavyWeps
	MultiSkins(0)=None
	MultiSkins(1)=None
	MultiSkins(2)=None
	MultiSkins(3)=None

	BloodPuffName="dnParticles.dnRobotSpark"
	BloodHitDecalName="DNGAme.DNOilHit"
	HitPackageClass=class'HitPackage_Steel'
	HitPackageLevelClass=class'HitPackage_DukeLevel'

	Health=350
	MaxHealth=350
	GroundSpeed=+00200.000000
	MyClassName="EDF Heavy Weapons"
}
