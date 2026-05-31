//=============================================================================
// SuicideDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon
//=============================================================================
class SuicideDamage extends DamageType;

DefaultProperties
{
	DamageName="Suicide"
	bShieldBlocks=false
	bBloodPool=false
	bEnviromentalDeath=true
	DeathMessage="bid farewell, cruel world!"
	Icon=Texture'Engine.hud_icons.dm_suicide'
}