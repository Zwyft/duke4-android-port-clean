//=============================================================================
// OctaBlaster 
// Edited by: Raimbow && Krispy
// Edited on: 8/4/2022
//
// Changelog;
//	    1/9/2023   - Misc Fixes from Raimbow
//	    2/12/2023  - Custom Pickup icons
//=============================================================================
class OctaBlaster extends dnWeaponNoMesh;

DefaultProperties
{
    RefireDelay=1.000000
    AmmoItemClass=Class'dnGame.HUDIndexItem_RPG'
    CrosshairIndex=7
    AmmoName=Class'dnGame.RocketPack'
    ReloadCount=1
    PickupAmmoCount(0)=30
    ProjectileClass=Class'dnGame.dnRocket_BrainBlast'
    bFireIgnites=True
    dnInventoryCategory=2
    dnCategoryPriority=3
    Icon=Texture'hud_effects.Inventory.mitem_octablaster'
    PickupIcon=Texture'hud_effects.am_octablaster'
    PickupViewMesh=DukeMesh'c_dnWeapon.w_rpg'
    PickupSound=Sound'a_inventory.Items.WeaponPickup'
    ItemName="OctaBlaster"
    CollisionHeight=8.000000
    SoundRadius=64
    SoundVolume=200
}
