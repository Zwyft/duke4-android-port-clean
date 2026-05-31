//=============================================================================
// FireDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon
//=============================================================================
class FireDamage extends DamageType;

DefaultProperties
{
	bShieldBlocks=false
	DamageName="Fire"
	DeathMessage="was burnt to a crisp."
	bBloodPool=false
	bEnviromentalDeath=true
	Icon=Texture'Engine.hud_icons.dm_fire'
}