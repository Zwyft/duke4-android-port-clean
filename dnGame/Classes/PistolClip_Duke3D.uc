/*-----------------------------------------------------------------------------
	PistolClip Duke3D
	Author: Brandon Reinhart / meowsandstuff
-----------------------------------------------------------------------------*/
class PistolClip_Duke3D extends Ammo;

#exec OBJ LOAD FILE=..\Meshes\c_dnWeapon.dmx
#exec OBJ LOAD FILE=..\Textures\m_dnWeapon.dtx

// Ammo mode/type:
// 0, Normal
// 1, Hollow Point
// 2, Armor Piercing

function class<Ammo> GetClassForMode(int Mode)
{
	switch (Mode)
	{
		case 0:
			return class'PistolClip_Duke3D';
	}
}

DefaultProperties
{
	 MaxAmmoMode=1
	 ModeDamageMultiplier(0)=1.0
	 ModeAccuracyModifier(0)=0.0
 	 CanPierceArmor(2)=1
	 ModeAmount(0)=12
     MaxAmmo(0)=200

     PickupViewMesh=Mesh'c_dnWeapon.A_PistolClip'
     PickupSound=Sound'a_inventory.Items.AmmoSnd'
     Physics=PHYS_Falling
     Mesh=Mesh'c_dnWeapon.A_PistolClip'
     bMeshCurvy=False
     CollisionRadius=12.0
     CollisionHeight=5.0
     bCollideActors=True
	 Skin=texture'm_dnWeapon.blackclip1BC'
	 LodMode=LOD_Disabled
	 PickupIcon=texture'hud_effects.am_eaglenormal'

	 ItemName="Glock 26 Clip"
}