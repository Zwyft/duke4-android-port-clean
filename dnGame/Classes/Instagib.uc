//=============================================================================
// Instagib Mutator
// Gives class'InstagibRifle' to player
// And removes misc stuff from map that aren't needed - Dark1
//=============================================================================

class Instagib extends Mutator;

// Checks Items and if they simply return false, get removed.
// Can probably be used to replace stuff
function bool CheckReplacement(Actor Other, out byte bSuperRelevant) 
{ 
    if (Other.IsA('dnWeapon')) // NEVER remove class "Weapon", only remove subclass dnWeapon, else the InstagibRifle will be gone too.
    {
      if (Other.IsA('InstagibRifle')) // Basically tells it to keep InstagibRifle
      {
        return true;
      }
      return false;
    }
    
    if (Other.IsA('ControllableTurret') || (Other.IsA('MedKit')) || (Other.IsA('VendSnack')) || (Other.IsA('ChainsawFuel') || Other.IsA('FreezerAmmo') || Other.IsA('HypoVial_Health') || Other.IsA('M16Clip') || Other.IsA('M16GAmmo') || Other.IsA('MultiBombAmmo') || Other.IsA('PistolClip') || Other.IsA('PistolClip_Duke3D') || Other.IsA('RocketPack') || Other.IsA('ShotgunAmmo') || Other.IsA('ShrinkAmmo') || Other.IsA('SnatcherFaceAmmo') || Other.IsA('SniperCell') || Other.IsA('TripMineAmmo') || Other.IsA('RiotShield') || Other.IsA('Steroids'))) // Removing Ammo and Inventory class will kill the InstagibRifle, so these stuff are removed individually.
    {
      if (Other.IsA('IGRifleCell')) // Keeps IGRIfleCell. If not kept, InstagibRifle will be removed too
      {
        return true;
      }
       return false;
    }
    return true;
}

DefaultProperties
{
  DefaultWeapon=Class'InstagibRifle'
}
