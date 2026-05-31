//=============================================================================
// Upgrade_HeatVision
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 2/12/2023
//
// Changelog:
//	   2/12/2023  - Added PickupSound
//=============================================================================
class Upgrade_HeatVision extends Inventory;

simulated function Activate()
{    
    if ( PlayerPawn( Owner ) != None && PlayerPawn( Owner ).Energy <= 0 )
        return;
    
	if ( Owner.IsA( 'PlayerPawn' ) )
		PlayerPawn( Owner ).HeatVision();
}

DefaultProperties
{
	bCanActivateWhileHandUp=true
    dnInventoryCategory=4
    dnCategoryPriority=2
    PickupIcon=texture'hud_effects.mitem_thermvisi'
    Icon=Texture'hud_effects.mitem_thermvisi'
    bActivatable=true
    SpecialKey=2
    ItemName="Heat Vision"
    RespawnTime=30
    PickupViewMesh=mesh'c_dukeitems.sos_powercell'
    PickupSound=Sound'a_inventory.Items.AmmoSnd'
    Mesh=mesh'c_dukeitems.sos_powercell'
}