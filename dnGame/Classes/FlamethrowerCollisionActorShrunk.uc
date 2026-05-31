//=============================================================================
// FlamethrowerCollisionActorShrunk
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 7/28/2022
//
// Changelog:
//	   10/25/2022 - Increased DamagePerTouch from 1 to 5. Added FullyShrunk prop
//=============================================================================
class FlamethrowerCollisionActorShrunk extends FlamethrowerCollisionActor;
var bool 	bFullyShrunk;

DefaultProperties
{
	DamagePerTouch=5
	bCollideWorld=false
	StartColHeight=2
	EndColHeight=10
	StartColRadius=2
	EndColRadius=10
	bBurning=true
	bFullyShrunk=true
}