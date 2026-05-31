//=============================================================================
// Upgrade_NightVision
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 2/12/2023
//
// Changelog:
//	   2/12/2023  - Added PickupSound
//=============================================================================
class Upgrade_NightVision extends Inventory;

simulated function Activate()
{
    if ( PlayerPawn(Owner) != None && PlayerPawn(Owner).Energy <= 0 )
        return;

	if (Owner.IsA('PlayerPawn'))
		PlayerPawn(Owner).NightVision();
}

DefaultProperties
{
	bCanActivateWhileHandUp=true
    dnInventoryCategory=4
    dnCategoryPriority=1
    PickupIcon=texture'hud_effects.mitem_nightvisi'
    Icon=Texture'hud_effects.mitem_nightvisi'
    bActivatable=true
    SpecialKey=3
    ItemName="Night Vision"
    RespawnTime=30
    PickupViewMesh=mesh'c_dukeitems.sos_powercell'
    PickupSound=Sound'a_inventory.Items.AmmoSnd'
    Mesh=mesh'c_dukeitems.sos_powercell'
}