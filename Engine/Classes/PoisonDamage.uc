//=============================================================================
// PoisonDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon
//=============================================================================
class PoisonDamage extends DamageType;

DefaultProperties
{
	bShieldBlocks=false
	bBloodPool=false
	bEnviromentalDeath=true
	DamageName="Poison"
	DeathMessage="couldn't find the antidote."
	Icon=Texture'Engine.hud_icons.dm_choking'
}