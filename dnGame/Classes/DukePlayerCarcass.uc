/*-----------------------------------------------------------------------------
	DukePlayerCarcass
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class DukePlayerCarcass extends dnCarcass;

function InitFor( RenderActor Other )
{
	// If our owner is a player set special properties.
	if ( Level.Game.bSearchBodies )
	{
		bUseTriggered		= true;
		bSearchable			= true;
		SearchableItems[0]	= PlayerPawn( Other ).Inventory.Class;
		ItemName			= PlayerPawn( Other ).PlayerReplicationInfo.PlayerName;
	}

	// Call the core initialization function.
	Super.InitFor( Other );
}

//=============================================================================
//Used
//=============================================================================
function Used( Actor Other, Pawn EventInstigator )
{
	local DollarCustom Cash;
	local int CarcassMoney;

	// Search for cash.
	if( bCanHaveCash )
	{
		CarcassMoney = PlayerPawn( Other ).Cash;

		Cash = spawn( class'DollarCustom' );
		if ( Cash != None )
		{
			Cash.MoneyAmount = CarcassMoney;
			Cash.Touch( EventInstigator );
			Cash.Destroy();
		}
	}

	Super.Used( Other, EventInstigator );
}

DefaultProperties
{
	Mass=100.000000
	Mesh=c_characters.edf1
	Physics=PHYS_Falling
	MasterReplacement=class'DukeMasterChunk'
	bPlayerOnly=true
}