//=============================================================================
// Steroids
// Created by:
// Edited by: Krispy
// Edited on: 2/12/2023
//
// Changelog:
//	   2/12/2023  - Fixed Steroid Looping sound
//=============================================================================
class Steroids extends Inventory;

#exec OBJ LOAD FILE=..\Textures\m_dukeitems.dtx
#exec OBJ LOAD FILE=..\Meshes\c_dukeitems.dmx
#exec OBJ LOAD FILE=..\Sounds\a_inventory.dfx

var float TimeChange;
var() sound SteroidsLoop;
var() float LoopTime;

state Activated
{
	function EndState()
	{
		bActive = false;		
	}
	
	function Tick( float DeltaTime )
	{
		// Count down steroids time remaining.
		TimeChange += DeltaTime*10;
		if ( TimeChange > 1 )
		{
			Charge -= int( TimeChange );
			TimeChange = TimeChange - int( TimeChange );
		}
		
		if ( Pawn( Owner ) == None )
		{
			UsedUp();
			return;		
		}
		
		if ( Charge < -0 )
			UsedUp();

	}
	
	function Activate()
	{
		// Cannot deactivate steroids.
	}
	
	simulated function Timer( optional int TimerNum )
	{
		local vector v;

		//PlaySound( SteroidsLoop );
		PlaySound( SteroidsLoop, SLOT_Interact,,, 10000 );
		v.x = 255;
		PlayerPawn( Owner ).ClientFlash( 100.0, v );
	}
	
	simulated function BeginState()
	{
		TimeChange = 0;
		//PlaySound( ActivateSound );
		PlaySound( SteroidsLoop, SLOT_Interact,,, 10000 );
		PlayerPawn( Owner ).SetPlayerSpeed( 1.2 );
		PlayerPawn( Owner ).AddEgo( 50 );
		PlayerPawn( Owner ).MeleeDamageMultiplier = 2.0;
		PlayerPawn( Owner ).SetTimer( 0.6, true, 3 );
		SetTimer( LoopTime, true );
		bActive = true;
	}
	
Begin:
}

function UsedUp() 
{
	PlayerPawn( Owner ).SetPlayerSpeed( 1.0 );
	PlayerPawn( Owner ).MeleeDamageMultiplier = 1.0;
	PlayerPawn( Owner ).SetTimer( 3.0, true, 3 );
	PlayerPawn( Owner ).AddDOT( DOT_Burnout, 20.0, 1.0, 1.0, None );

	Super.UsedUp();	
}

DefaultProperties
{
	LoopTime=0.600000
	SteroidsLoop=Sound'a_inventory.Hypo.LoopSteroids'
	bActivatable=true
	RespawnTime=0.0
	Charge=300
	MaxCharge=300
	Icon=Texture'hud_effects.mitem_steroids'
	RemoteRole=ROLE_DumbProxy
	AmbientGlow=96
	CollisionRadius=22.000000
	CollisionHeight=4.000000
}
