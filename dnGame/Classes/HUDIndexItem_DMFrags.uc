/*-----------------------------------------------------------------------------
	HUDIndexItem_EGO
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class HUDIndexItem_DMFrags extends HUDIndexItem;

function DrawItem( canvas C, DukeHUD HUD, float YPos )
{
	local Pawn PawnOwner;

	PawnOwner = HUD.PawnOwner;

	Value = dnDeathmatchGameHUD( HUD ).Score;
	MaxValue = dnDeathmatchGameHUD( HUD ).FragLimit;

	Super.DrawItem( C, HUD, YPos );
}

DefaultProperties
{
	Text="FRAGS"
	StopLightingBar = false
	FlashingBar = false
}