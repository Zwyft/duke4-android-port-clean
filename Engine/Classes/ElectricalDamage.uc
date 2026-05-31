//=============================================================================
// ElectricalDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon & Name
//=============================================================================
class ElectricalDamage extends DamageType;

DefaultProperties
{
	DamageName="Electrical"
	DeathMessage="couldn't contain the watts."
	bShieldBlocks=false
	bEnviromentalDeath=true
	Icon=Texture'Engine.hud_icons.dm_electric'
}