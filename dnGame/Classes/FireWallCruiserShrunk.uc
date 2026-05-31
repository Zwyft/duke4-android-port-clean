//=============================================================================
// FireWallCruiserShrunk
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 7/28/2022
//
// Changelog:
//	   10/25/2022 - Increased FireDamage from 5 to 30. Added FullyShrunk prop
//=============================================================================
class FireWallCruiserShrunk extends FireWallCruiser;
var bool bFullyShrunk;

DefaultProperties
{
	FireWallEffectClass=class'dnParticles.dnFlameThrowerFX_Shrunk_WallFlame'
	AccelRate=500
	GroundSpeed=250
	CollisionRadius=20
	CollisionHeight=10
	FireDamage=30.0
	SoundVolume=100
	SoundRadius=40
	SoundPitch=80
	bFullyShrunk=true
}