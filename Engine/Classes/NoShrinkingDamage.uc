//=============================================================================
// NoShrinkingDamage
// Created by: Brandon Reinhart
// Edited by: Futuretime23 & Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   10/25/2022 - Merged Fixes from Future's DNF Modpack, Thanks Futuretime23!
//	   1/9/2023   - Added Damage Icon & Name
//=============================================================================
class NoShrinkingDamage extends DamageType;

DefaultProperties
{
	bBloodEffect=false
	DamageName="Expand"
	bBloodPool=false
	FlashFog=(X=0.500000,Y=0.500000,Z=20.500000)
	Icon=Texture'hud_effects.ingame_hud.dmg_expand'
}