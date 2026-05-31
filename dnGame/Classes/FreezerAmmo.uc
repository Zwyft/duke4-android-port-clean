//=============================================================================
// FreezerAmmo
// Created by: Brandon Reinhart
// Edited by: Futuretime23, Krispy, LiquidOtacon
// Edited on: 3/26/2023
//
// Changelog:
//	     10/25/2022 - Replaced m16 placeholders with proper freezer items
//        2/12/2023  - Addedd custom freezer ammo icon
//        3/26/2023 -    Added Ice Canister mesh and fixed spelling LO
//=============================================================================
class FreezerAmmo extends Ammo;

DefaultProperties
{
     ModeAmount(0)=50
     MaxAmmo(0)=300
	PickupIcon=texture'hud_effects.am_coolantcan'
     PickupViewMesh=DukeMesh'c_dnWeapon.a_icecanister'
     PickupSound=Sound'a_inventory.Items.AmmoSnd'
     Physics=PHYS_Falling
     Mesh=DukeMesh'c_dnWeapon.a_icecanister'
     bMeshCurvy=False
     CollisionRadius=12.0
     CollisionHeight=6.0
     bCollideActors=True
     LodMode=LOD_Disabled
     ItemName="Ice Canister"
}