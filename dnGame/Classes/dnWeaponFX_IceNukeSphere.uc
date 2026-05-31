//=============================================================================
// dnWeaponFX_IceNukeSphere
// Created by: Charlie Wiederhold
// Created on: 5/25/2001
// Edited by: Futuretime23
// Edited on: 10/22/2022
//
// Changelog:
//	   10/25/2022 - Added weapon sound effect
//=============================================================================
class dnWeaponFX_IceNukeSphere extends dnWeaponFX;

#exec OBJ LOAD FILE=..\meshes\c_fx.dmx
#exec OBJ LOAD FILE=..\Sounds\dnsWeapn.dfx

var float			TimePassed;
var float			TimeToDie;

//=============================================================================
//	PreBeginPlay
//=============================================================================
function PreBeginPlay()
{
	TimeToDie = LifeSpan;
	Super.PreBeginPlay();
}
			
//=============================================================================
// Script updates:
// Periodic update:
//=============================================================================
function Tick(float DeltaTime)

{
	ScaleGlow = 1 - (TimePassed / TimeToDie);
	TimePassed	+= DeltaTime;
}


DefaultProperties
{
     MountOnSpawn(0)=(ActorClass=Class'dnParticles.dnFreezeRayFX_IceNuke_ResidualCold',SetMountOrigin=True,MountOrigin=(Z=64.000000),SurviveDismount=True)
     MountOnSpawn(1)=(ActorClass=Class'dnParticles.dnFreezeRayFX_IceNuke_IceSpray',SurviveDismount=True)
     MountOnSpawn(2)=(ActorClass=Class'dnParticles.dnFreezeRayFX_IceNuke_Flash')
     IdleAnimations(0)=None
     PendingSequences(0)=(PlaySequence=small)
     CurrentPendingSequence=0
     bNotTargetable=True
     LifeSpan=10.000000
     Skin=Texture't_firefx.icespray2.iceshardCRC'
     Mesh=DukeMesh'c_FX.efxsphere1'
     AmbientSound=Sound'dnsWeapn.Freezer.FRIceNukeAMB'
}
