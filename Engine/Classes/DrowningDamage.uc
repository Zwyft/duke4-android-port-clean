//=============================================================================
// DrowningDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon & Name
//=============================================================================
class DrowningDamage extends DamageType;

DefaultProperties
{
	bShieldBlocks=false
	bEnviromentalDeath=true
	DamageName="Drown"
	DeathMessage="faceplanted the ground."
	Icon=Texture'Engine.hud_icons.dm_water'
}