//=============================================================================
// dnGrenadeShrunk
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 7/27/2022
//
// Changelog:
//	   10/25/2022 - Increased Damage from 15 to 100
//=============================================================================
class dnGrenadeShrunk extends dnGrenade;

DefaultProperties
{
	DrawScale=0.35
	Damage=100.0
	MomentumTransfer=12500
	ExplosionClass=class'dnGrenadeFX_Shrunk_Explosion_Flash'
}