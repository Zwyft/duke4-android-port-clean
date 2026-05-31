//=============================================================================
// dnRocket_ShrinkBlastShrunk
// Created by: Futuretime23
// Created on: 7/25/2022
//
// Changelog:
//	   10/25/2022 - Added file
//=============================================================================
class dnRocket_ShrinkBlastShrunk extends dnRocket_ShrinkBlast;

#exec OBJ LOAD FILE=..\Meshes\c_fx.dmx
#exec OBJ LOAD FILE=..\sounds\D3DSounds.dfx


DefaultProperties
{
     Damage=0.0
     DamageRadius=100.0
     DamageClass=class'NoShrinkingDamage'
     TrailClass=Class'dnParticles.dnBrainBlastFX_Plasma'
     AdditionalMountedActors(0)=(ActorClass=Class'dnParticles.dnBrainBlastFX_ShrinkBlast_CenterGlow')
     speed=1000.000000
     MaxSpeed=1000.000000
     MomentumTransfer=10000
     Texture=None
     Mesh=DukeMesh'c_FX.ShrinkBlast'
     DrawScale=0.275000
}
