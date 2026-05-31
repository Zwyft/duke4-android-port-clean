//=============================================================================
// AtomicHealth
// Created by: Futuretime23
// Edited by: Krispy, LiquidOtacon
// Created on: 10/23/2022
//
// Atomico, se dice atomico.
//
// Changelog:
//	   10/25/2022 - Added file
//     2/12/2023  - Move audiofile to a soundpackgage
//	   5/4/2023	  - Fixed to it animates properly - LO
//=============================================================================
class AtomicHealth extends Inventory;

#exec OBJ LOAD FILE=..\Sounds\dnsMaterials.dfx
#exec OBJ LOAD FILE=..\Meshes\modpack.dmx

var() int HealingAmount;

function PreBeginPlay()
{
	PlayAnim( 'Spin' );
	Super.PreBeginPlay();
}

function PostBeginPlay()
{
	PlayAnim( 'Spin' );
	Super.PostBeginPlay();
}

function AnimEnd()
{
	LoopAnim( 'Spin' );
}

function DoPickup( Actor Other )
{
	local Pawn P;

	P = Pawn( Other );

	// Add the item's distinctiveness to our own.
	P.AddEgo( HealingAmount, false );

	// Display a pickup message.
	DisplayPickupEvent( Self, Other );

	// Eat it.
	if ( Other.IsA( 'DukePlayer' ) )
		PlaySound( sound'a_inventory.Items.AtomicPickup', SLOT_Talk, 15.0 );

	// Get rid of...SPIDER
	SetRespawn();
}

auto state Pickup
{	
    function bool ValidTouch( actor Other, optional bool bCheckWall )
    {
        return ( Super.ValidTouch( Other, bCheckWall ) && Other.bIsRenderActor && ( RenderActor( Other ).Health < 200 ) );
    }

	function Touch( actor Other )
	{			
		if ( bDontPickupOnTouch )
			return;

		if ( ValidTouch( Other, true ) ) 
			DoPickup( Other );
	}

	function Used( Actor Other, Pawn EventInstigator )
	{
		if ( ValidTouch( Other ) )
			DoPickup( Other );
	}
}

DefaultProperties
{
	PickupIcon=None
	HealingAmount=50
	LodMode=LOD_Disabled
	ItemName="Atomic Health"
	ItemLandSound=sound'dnsMaterials.LthrMtlDamp18'
	RespawnTime=30.000000
	Mesh=DukeMesh'modpack.Items.AtomicHealth'
	PickupViewMesh=DukeMesh'modpack.Items.AtomicHealth'
	SpawnOnHitClassString="dnParticles.dnBulletFX_FabricSpawner"
}
