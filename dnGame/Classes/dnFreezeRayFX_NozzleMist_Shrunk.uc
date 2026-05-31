//=============================================================================
// dnFreezeRayFX_NozzleMist_Shrunk
// Created by: Futuretime23
// Created on: 8/2/2022
//
// Changelog:
//	   10/25/2022 - Added file
//=============================================================================
class dnFreezeRayFX_NozzleMist_Shrunk extends dnFreezeRayFX;

#exec OBJ LOAD FILE=..\Textures\t_generic.dtx

DefaultProperties
{
     Enabled=False
     SpawnPeriod=0.050000
     Lifetime=0.750000
     RelativeSpawn=True
     InitialVelocity=(X=80.000000,Z=0.000000)
     InitialAcceleration=(Z=160.000000)
     MaxVelocityVariance=(X=64.000000,Y=32.000000,Z=32.000000)
     UseZoneGravity=False
     Textures(0)=Texture't_generic.Rain.genrain7RC'
     StartDrawScale=0.125000
     EndDrawScale=0.500000
     RotationVariance=65535.000000
     UpdateWhenNotVisible=True
     TriggerOnSpawn=False
     AlphaEnd=0.000000
     CollisionRadius=0.000000
     CollisionHeight=0.000000
     Style=STY_Translucent
     bUnlit=True
}
