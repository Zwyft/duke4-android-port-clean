//=============================================================================
// IceNuke
// Created by: Brandon Reinhart
// Edited by: Futuretime23, LiquidOtacon
// Edited on: 3/26/2023
//
// Changelog:
//	   10/25/2022 - Added sound effects. Added DamageClass, Damage, and Mesh props
//		3/26/2023 - Replaced with Ice Canister mesh
//=============================================================================
class IceNuke extends dnGrenade;

#exec OBJ LOAD FILE=..\Sounds\dnsWeapn.dfx

simulated function Landed( vector HitNormal )
{
	Explode( Location + vect(0,0,48) );
	PlaySound(Sound'dnsWeapn.Freezer.FRIceNuke', SLOT_Talk, 15.0);
}

simulated function HitWall( vector HitNormal, actor Wall )
{
	Explode( Location + vect(0,0,48) );
	PlaySound(Sound'dnsWeapn.Freezer.FRIceNuke', SLOT_Talk, 15.0);
}

DefaultProperties
{
	ExplosionClass=class'dnWeaponFX_IceNukeSphere'
	DamageClass=class'ColdDamage'
	Damage=0
	Mesh=DukeMesh'c_dnWeapon.a_icecanister'
}