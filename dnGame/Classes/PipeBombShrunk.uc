//=============================================================================
// PipeBombShrunk
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 7/27/2022
//
// Changelog:
//	   10/25/2022 - Increased Damage from 15 to 100
//=============================================================================
class PipeBombShrunk extends PipeBomb;

DefaultProperties
{
	DrawScale=0.35
	ExplosionClass=class'dnMultibombFX_Shrunk_Explosion_Flash'
	Damage=100.0
	MomentumTransfer=12500
}
