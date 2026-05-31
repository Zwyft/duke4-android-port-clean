//=============================================================================
// InstagibDamage
// Created by: Brandon Reinhart
// Edited by: Futuretime23 & Krispy
// Edited on: 1/9/2023
//
// Changelog:
//	   10/25/2022 - Merged Fixes from Future's DNF Modpack, Thanks Futuretime23!
//	   1/9/2023   - Added Damage Icon & Name
//=============================================================================
class InstagibDamage extends DamageType;

DefaultProperties
{	
	bGibDamage=true
	GibChance=100.00
	bFlyCarcass=true
	bBloodPool=true
	bInstagibDamage=true
	bEnviromentalDeath=true
	DamageName="Instagib"
	DeathMessage="got reduced to atoms."
	Icon=Texture'Engine.hud_icons.dm_suicide'
}