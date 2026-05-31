//=============================================================================
// DollarCustom
// Created by: Krispy
// Edited by: 
// Edited on: 2/24/2023
//
// Changelog:
//	   2/24/2023 - File create
//=============================================================================
class DollarCustom extends Money;

#exec OBJ LOAD FILE=..\Meshes\c_generic.dmx

var( Money ) int	MoneyAmount;

function bool HandlePickupQuery( inventory Item )
{
	// If there's nothing in our inventory after this one, do default behavior.
	if ( Inventory == None )
		return false;

	// Ask the next item to try.
	return Inventory.HandlePickupQuery( Item );
}

function DisplayPickupEvent( Inventory Inv, Actor ByOwner )
{
	Super( Inventory ).DisplayPickupEvent( Inv, ByOwner );

	if ( ByOwner.IsA( 'PlayerPawn' ) )
		PlayerPawn( ByOwner ).AddCash( MoneyAmount );
}

DefaultProperties
{
	PickupViewScale = 2.0
	PickupViewMesh = mesh'c_generic.dollarwad'
	Mesh=mesh'c_generic.dollarwad'
	CollisionRadius = 4
	CollisionHeight = 4
	ItemName = "Lots of Cash"
	PickupIcon = texture'hud_effects.am_cash'
}