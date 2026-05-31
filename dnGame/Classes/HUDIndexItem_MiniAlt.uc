//=============================================================================
// HUDIndexItem_MiniAlt 
// Create by: Raimbow
// Create on: 8/4/2022
//
// Changelog;
//	    1/9/2023   - File Created
//=============================================================================
class HUDIndexItem_MiniAlt extends HUDIndexItem_AltAmmo;

var localized string AmmoNames[2];
var localized string WeaponStates[4];

simulated function DrawItem(canvas C, DukeHUD HUD, float YPos)
{
	local float XL, YL, YLa;
	local float sX, sY;
	local int i;
	local MiniGun DukeWeapon;

	DukeWeapon = MiniGun(HUD.PawnOwner.Weapon);
	if (DukeWeapon == None)
		return;

	YPos = int(YPos);
	sX = HUD.HUDScaleX;
	sY = HUD.HUDScaleY;
	C.DrawColor = BarColor;
	BarColor = HUD.TextColor;

	// Draw Index entry.
	SetTextFont( C, HUD );
	C.TextSize( Text, XL, YL, FontScaleX, FontScaleY );
	C.SetPos( HUD.TextRightAdjust-XL, YPos );
	C.DrawText( Text,,,, FontScaleX, FontScaleY );

	// Draw checking messages.
	C.TextSize( AmmoNames[2], XL, YLa, FontScaleX, FontScaleY );
	C.SetPos( HUD.BarPos, YPos );
	C.DrawText( AmmoNames[2],,,, FontScaleX, FontScaleY  );
	C.TextSize( WeaponStates[DukeWeapon.Check], XL, YL, FontScaleX, FontScaleY );
	C.SetPos( HUD.BarPos+128.0*sX-XL, YPos );
	C.DrawText( WeaponStates[DukeWeapon.Check],,,, FontScaleX, FontScaleY );

	C.DrawColor = HUD.WhiteColor;
}

DefaultProperties
{
	Text="STATE"
	AmmoNames(1)="Mini-Gun"
	WeaponStates(0)="[IDLE]"
	WeaponStates(1)="[SPIN]"
	WeaponStates(2)="[FIRE]"
	WeaponStates(3)="[STOP]"
}