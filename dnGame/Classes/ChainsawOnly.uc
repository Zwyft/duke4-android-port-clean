//=============================================================================
// Chainsaw Mutator
// Gives class'InfChainsaw' to player
// And removes misc stuff from map that aren't needed - Dark1
//=============================================================================

class ChainsawOnly extends Mutator;

function PostBeginPlay()
{
	local Actor A;

	foreach allactors( class'Actor', A )
        if(A != None){
            if(A.IsA('Inventory') && !A.IsA('RiotShield') && !A.IsA('Medkit')){
               A.Destroy();
             }
            if(A.IsA('dnWeapon')){
               A.Destroy();
             }
        }
    dnDeathmatchGame(Level.Game).bNoPistol = True;
    Super.PostBeginPlay();
}

DefaultProperties
{
  DefaultWeapon=Class'dnGame.InfChainsaw'
}

