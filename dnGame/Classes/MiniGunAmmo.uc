//=============================================================================
// MiniGunAmmo 
// Create by: Raimbow
// Create on: 8/4/2022
//
// Changelog;
//	    1/9/2023   - File Created
//=============================================================================
class MiniGunAmmo extends Ammo;

function bool UseAmmo(int AmountNeeded)
{
	ModeAmount[0] -= AmountNeeded;
	return true;
}

simulated function int GetModeAmount(int Mode)
{
	return ModeAmount[0];
}

function SetModeAmount(int Mode, int Amount)
{
}

simulated function int GetModeAmmo()
{
	return ModeAmount[0];
}

function SetModeAmmo(int Amount)
{

}

simulated function NextAmmoMode()
{
	AmmoMode++;
	if (AmmoMode >= MaxAmmoMode)
		AmmoMode = 0;
}

DefaultProperties
{
	ModeAmount(0)=50
	MaxAmmo(0)=250
	PickupIcon=Texture'Engine.hud_icons.dm_turret'
	PickupViewMesh=Mesh'c_dnWeapon.a_icecannister'
	PickupSound=Sound'a_inventory.Items.AmmoSnd'
	Physics=PHYS_Falling
	Mesh=Mesh'c_dnWeapon.A_icecannister'
	bMeshCurvy=False
	CollisionRadius=12.0
	CollisionHeight=6.0
	bCollideActors=True
	LodMode=LOD_Disabled
	ItemName="EDF-209 Mini-Gun Rounds"
}