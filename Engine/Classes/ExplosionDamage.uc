//=============================================================================
// ExplosionDamage
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Added Damage Icon & Name
//=============================================================================
class ExplosionDamage extends DamageType;

DefaultProperties
{
	DamageName="Explosion"
	DeathMessage="blown up."
	bGibDamage=true
	gibChance=0.75
	bFlyCarcass=true
	bEnviromentalDeath=true
	Icon=Texture'Engine.hud_icons.dm_suicide'
}