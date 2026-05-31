//=============================================================================
// dnWeaponFX_IceNukeSphere_Shrunk
// Created by: Futuretime23
// Created on: 8/2/2022
//
// Changelog:
//	   10/25/2022 - Added file
//=============================================================================
class dnWeaponFX_IceNukeSphere_Shrunk extends dnWeaponFX;

#exec OBJ LOAD FILE=..\meshes\c_fx.dmx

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
     MountOnSpawn(0)=(ActorClass=Class'dnParticles.dnFreezeRayFX_IceNuke_ResidualCold_Shrunk',SetMountOrigin=True,MountOrigin=(Z=64.000000),SurviveDismount=True)
     MountOnSpawn(1)=(ActorClass=Class'dnParticles.dnFreezeRayFX_IceNuke_IceSpray_Shrunk',SurviveDismount=True)
     MountOnSpawn(2)=(ActorClass=Class'dnParticles.dnFreezeRayFX_IceNuke_Flash_Shrunk')
     IdleAnimations(0)=None
     PendingSequences(0)=(PlaySequence=small)
     CurrentPendingSequence=0
     bNotTargetable=True
     LifeSpan=23.000000
     Skin=Texture't_firefx.icespray2.iceshardCRC'
     Mesh=DukeMesh'c_FX.efxsphere1'
     DrawScale=0.25
}
