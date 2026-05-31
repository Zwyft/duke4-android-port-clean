//=============================================================================
// CrushingDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon & Name
//=============================================================================
class CrushingDamage extends DamageType;

DefaultProperties
{
	bGibDamage=true
	bBloodEffect=true
	bEnviromentalDeath=true
	DamageName="Crush"
	DeathMessage="was squished too much."
	bShieldBlocks=false
	Icon=Texture'Engine.hud_icons.dm_suicide'
}