//=============================================================================
// StickyBombShrunk
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 8/2/2022
//
// Changelog:
//	   10/25/2022 - Increased Damage from 15 to 100. Added FullyShrunk propw
//=============================================================================
class StickyBombShrunk extends StickyBomb;
var bool		bFullyShrunk;

DefaultProperties
{
	DrawScale=0.35
	Damage=100.0
	MomentumTransfer=12500
	ExplosionClass=class'dnMultibombFX_Shrunk_Explosion_Flash'
	bFullyShrunk=true
}