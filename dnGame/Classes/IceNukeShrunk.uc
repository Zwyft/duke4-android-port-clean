//=============================================================================
// IceNukeShrunk
// Created by: Futuretime23
// Modified by: LiquidOtacon
// Created on: 4/10/2023
//
// Changelog:
//	   10/25/2022 - Added file
//	   4/10/2023 - Fixed IceCanister Mesh - LO
//=============================================================================
class IceNukeShrunk extends IceNuke;

DefaultProperties
{
	ExplosionClass=class'dnWeaponFX_IceNukeSphere_Shrunk'
	DamageClass=class'ColdDamage'
	Damage=0
	Mesh=DukeMesh'c_dnWeapon.a_icecanister'
	DrawScale=0.35
}