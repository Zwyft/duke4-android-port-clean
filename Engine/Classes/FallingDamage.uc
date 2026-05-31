//=============================================================================
// FallingDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon & Name
//=============================================================================
class FallingDamage extends DamageType;

DefaultProperties
{
	DamageName="Fall"
	DeathMessage="fell to a clumsy, painful death."
	bGibDamage=true
	bShieldBlocks=false
	bEnviromentalDeath=true
	Icon=Texture'Engine.hud_icons.dm_fall'
}