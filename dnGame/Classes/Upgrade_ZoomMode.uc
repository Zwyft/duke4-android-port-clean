//=============================================================================
// Upgrade_ZoomMode
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 2/12/2023
//
// Changelog:
//	   2/12/2023  - Added PickupSound
//=============================================================================
class Upgrade_ZoomMode extends Inventory;

simulated function Activate()
{
	if ( Owner.IsA( 'PlayerPawn' ) )
		PlayerPawn( Owner ).ZoomDown();
}

DefaultProperties
{
	bCanActivateWhileHandUp=true
    dnInventoryCategory=4
    dnCategoryPriority=0
    PickupIcon=texture'hud_effects.mitem_digizoom'
    Icon=Texture'hud_effects.mitem_digizoom'
    bActivatable=true
    SpecialKey=1
    ItemName="Zoom Vision"
    RespawnTime=30
    PickupSound=Sound'a_inventory.Items.AmmoSnd'
	PickupViewMesh=mesh'c_dukeitems.sos_powercell'
	Mesh=mesh'c_dukeitems.sos_powercell'
}