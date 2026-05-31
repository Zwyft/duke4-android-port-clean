//=============================================================================
// dnEMPShockFX_SparkBeamA
// Created by: Charlie Wiederhold
// Created on: 2/16/2001
// Edited by: Futuretime23
// Edited on: 10/10/2022
//
// Changelog:
//		10/25/2022 - SparkBeam LifeSpan decreased from 1.1 to 1.05
//=============================================================================
class dnEMPShockFX_SparkBeamA extends BeamSystem;

// Spark beam that the robot sends to their target

#exec OBJ LOAD FILE=..\Textures\t_generic.dtx

function PostBeginPlay()
{
	Super.PostBeginPlay();

	Enable( 'Tick' );
}

function Tick( float Delta )
{
	if ( Physics != PHYS_MovingBrush )
	{
		SetPhysics( PHYS_MovingBrush );
		Disable( 'Tick' );
	}
}

DefaultProperties
{
     TesselationLevel=5
     MaxAmplitude=25.000000
     MaxFrequency=0.000010
     BeamColor=(G=128,B=255)
     BeamEndColor=(G=128,B=255)
     BeamStartWidth=6.000000
     BeamEndWidth=6.000000
     BeamTexture=Texture't_generic.beameffects.beam5bRC'
     BeamTextureScaleX=4.000000
     TriggerType=BSTT_Reset
     Event=HitMe
     LifeSpan=1.050000
     Style=STY_Translucent
     bUnlit=True
}
