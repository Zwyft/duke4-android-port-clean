//=============================================================================
// dnRocketShrunk
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 7/28/2022
//
// Changelog:
//	   10/25/2022 - Added bFullyShrunk, Increased Damage from 15 to 100
//=============================================================================
class dnRocketShrunk extends dnRocket;
var bool 	bFullyShrunk;

DefaultProperties
{
	Damage=100.0
	MomentumTransfer=20000
	DrawScale=0.35
	ExplosionClass=class'dnParticles.dnRocketFX_Shrunk_Explosion_Flash'
	bFullyShrunk=true
}