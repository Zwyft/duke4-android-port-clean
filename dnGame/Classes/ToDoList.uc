//=============================================================================
// ToDoList
// Created by: Brandon Reinhart
// Edited by: Krispy
// Edited on: 2/12/2023
//
// This inventory item assumes single player only.
//
// Changelog:
//	   2/12/2023  - Added PickupSound
//=============================================================================
class ToDoList extends Inventory;

function Activate()
{
	DukeHUD( PlayerPawn( Owner ).MyHUD ).ShowObjectives();
}

DefaultProperties
{
	dnInventoryCategory=6
	dnCategoryPriority=0
	Icon=Texture'hud_effects.mitem_todo'
	bActivatable=true
	ItemName="Objectives List"
}