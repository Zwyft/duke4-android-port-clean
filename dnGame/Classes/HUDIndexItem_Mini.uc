//=============================================================================
// HUDIndexItem_Mini 
// Create by: Raimbow
// Create on: 8/4/2022
//
// Changelog;
//	    1/9/2023   - File Created
//=============================================================================
class HUDIndexItem_Mini extends HUDIndexItem_Ammo;

simulated function DrawItem(canvas C, DukeHUD HUD, float YPos)
{
	local dnWeapon DukeWeapon;

	DukeWeapon = dnWeapon(HUD.PawnOwner.Weapon);
	if (DukeWeapon == None)
		return;

	Value = DukeWeapon.AmmoType.GetModeAmount(0);
	MaxValue = DukeWeapon.AmmoType.MaxAmmo[0];

	Super(HUDIndexItem).DrawItem( C, HUD, YPos );
}

DefaultProperties
{
	Text="AMMO"
}