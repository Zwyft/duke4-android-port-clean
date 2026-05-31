//=============================================================================
// DamageType
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 4/14/2023
//
// 	DamageTypes are never instantiated.  They are used as statics only.
//
// Changelog;
//		10/25/2022 - Added bInstagibDamage variable
//		4/14/2023  - Fixed Death Icons
//=============================================================================
class DamageType extends InfoActor
	native
	abstract;

// Massive Hack to get textures going up
#exec Texture Import File=Textures\damagetypes\dm_biochemical.pcx Name=dm_biochemical GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_choking.pcx Name=dm_choking GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_drown.pcx Name=dm_drown GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_electric.pcx Name=dm_electric GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_emp.pcx Name=dm_emp GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_fall.pcx Name=dm_fall GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_fire.pcx Name=dm_fire GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_freeze.pcx Name=dm_freeze GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_nuke.pcx Name=dm_nuke GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_radiation.pcx Name=dm_radiation GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_steroidburnout.pcx Name=dm_steroidburnout GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_suicide.pcx Name=dm_suicide GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_turret.pcx Name=dm_turret GROUP="hud_icons" Mips=Off Flags=2
#exec Texture Import File=Textures\damagetypes\dm_mightyfoot.pcx Name=dm_mightyfoot GROUP="hud_icons" Mips=Off Flags=2

var bool				bGibDamage;
var bool				bBloodEffect;
var localized string	DamageName;
var localized string    DeathMessage;
var float				FlashScale;
var vector				FlashFog;
var float				gibChance;
var bool				bFlyCarcass;
var bool				bShieldBlocks;
var bool                bBloodPool;
var bool				bInstagibDamage;
var bool				bEnviromentalDeath;
var Texture				Icon;

DefaultProperties
{
	DeathMessage="%o was killed by %k's %w"
	bEnviromentalDeath=false
	gibChance=1.0
	FlashScale=-0.019
	FlashFog=(X=20.500000,Y=0.500000,Z=0.500000)
	bShieldBlocks=true
}
