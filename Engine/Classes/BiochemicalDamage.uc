//=============================================================================
// BiochemicalDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon
//=============================================================================
class BiochemicalDamage extends DamageType;

DefaultProperties
{
	bShieldBlocks=false
	DamageName="Biochemical"
	DeathMessage="was melted away."
	bEnviromentalDeath=true
	bBloodPool=false
	Icon=Texture'Engine.hud_icons.dm_biochemical'
}