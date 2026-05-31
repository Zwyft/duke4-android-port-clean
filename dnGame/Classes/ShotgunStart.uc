//-----------------------------------------------------------
// ShotgunStart
// Start out with a shotgun instead of Pistol - Dark1
//-----------------------------------------------------------
class ShotgunStart extends Mutator;

function PreBeginPlay()
{
	dnDeathmatchGame(Level.Game).bNoPistol = True;
}

function ModifyPlayer(Pawn Other)
{
    if (Other.IsA('PlayerPawn'))
       Level.Game.GiveWeaponTo(Other,class'Shotgun',True);

	if (NextMutator != None)
		NextMutator.ModifyPlayer(Other);
}
