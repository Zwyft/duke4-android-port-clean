//=============================================================================
// ColdDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon
//=============================================================================
class ColdDamage extends DamageType;

DefaultProperties
{
	bShieldBlocks=false
	bBloodPool=false
	bEnviromentalDeath=true
	DamageName="Cold"
	DeathMessage="was frozen to death."
	Icon=Texture'Engine.hud_icons.dm_freeze'
}