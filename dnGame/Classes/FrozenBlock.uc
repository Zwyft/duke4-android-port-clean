//=============================================================================
// FrozenBlock
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 7/28/2022
//
// Changelog:
//	   10/25/2022 - Added LifeSpan and DestroyOnDismount props
//=============================================================================
class FrozenBlock extends Item
	abstract;

// c_fx.frozen_abdomen, frozen_arm, frozen_legs

DefaultProperties
{
	LifeSpan=10.00000
	DrawType=DT_Mesh
	DrawScale=1.0
	Physics=PHYS_MovingBrush
	MountType=MOUNT_MeshBone
	DestroyOnDismount=true
}