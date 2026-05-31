//=============================================================================
// Upgrade_EMP
// Created by: Brandon Reinhart
// Edited by: Futuretime23 & Krispy
// Edited on: 8/2/2022
//
// Changelog:
//	   10/25/2022 - Frozen check
//     2/12/2023  - Added PickupSound
//=============================================================================
class Upgrade_EMP extends Inventory;

var() int EnergyRequirement ?("Energy Requirement for the EMP");
var() float MaxRadius       ?("Radius of the effect of the EMP");
var() float EMPTime         ?("Amount of time between EMPEvent and unEMPEvent");
var() float RadiusVelocity  ?("Speed in which the radius of the EMP blast grows");

var float currentRadius;
var float TotalTime;

function Activate()
{   
    local PlayerPawn P;
	local EMPulse Pulse;

    P = PlayerPawn( Owner );
	if ( P.bFrozen )
	    return;
	
    //Check to see if we have enough power
    if ( P != None )
    {        
        if ( P.Energy < EnergyRequirement ) // Not enough power, play negative sound
        {
            PlaySound( Sound'ts01.Duke3D_lsrbmbpt' );
            //BroadcastMessage("Error in module EMP_BLAST.DLL at 0xDEAFD00C.");
            return;
        }

        // Remove the Energy from owner
        P.Energy -= EnergyRequirement;

        // Spawn a pulse effect at the owner's origin
        Pulse = spawn( class'EMPulse', Owner, , P.Location );
        if ( Pulse != None )
        {
            Pulse.SetOwner( P );
            Pulse.MaxRadius = MaxRadius;
            Pulse.EMPTime = EMPTime;
            Pulse.RadiusVelocity = RadiusVelocity;
            Pulse.AttachActorToParent( Owner, false, false );

            // Reset current Radius
            Pulse.currentRadius = 0;
            Pulse.TotalTime = 0;
            Enable( 'Tick' );
        }
    }
}

DefaultProperties
{
	bCanActivateWhileHandUp = true
    dnInventoryCategory = 4
    dnCategoryPriority = 3
    PickupIcon = texture'hud_effects.mitem_emp'
    Icon = Texture'hud_effects.mitem_emp'
    bActivatable = true
    EnergyRequirement = 30
    MaxRadius = 300
    RadiusVelocity = 600
    EMPTime = 10.0
    ItemName = "Electromagnetic Pulse"
    RespawnTime = 30
    PickupViewMesh = DukeMesh'c_dukeitems.sos_powercell'
    PickupSound = Sound'a_inventory.Items.AmmoSnd'
    Mesh = DukeMesh'c_dukeitems.sos_powercell'
}