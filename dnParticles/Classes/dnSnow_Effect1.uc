//=============================================================================
// dnSnow_Effect1.
//=============================================================================

// Not Cole

class dnSnow_Effect1 extends dnRainFX;

DefaultProperties
{
     GroupID=66
     SpawnNumber=30
     SpawnPeriod=0.100000
     PrimeCount=40
     PrimeTime=4.000000
     PrimeTimeIncrement=0.05000
     MaximumParticles=4000
     Lifetime=20.000000
     SpawnAtHeight=True
     SpawnOffset=(Z=-10.000000)

     InitialVelocity=(X=0.000000,Z=-20.000000)
     InitialAcceleration=(Z=1.000000)
     MaxVelocityVariance=(X=0.000000,Y=0.000000)
     RealtimeVelocityVariance=(Z=0.500000)
     UseZoneGravity=False
     UseLines=False
     SineWaveFrequency=100.00000
     VelocityAmplitude=(X=50.000000,Y=50.00000)
     LineStartColor=(R=169,G=169,B=175)
     LineEndColor=(R=169,G=169,B=175)
     Textures(0)=Texture't_generic.iceparticles.icepatch1arc'
     Textures(1)=Texture't_generic.iceparticles.icepatch1brc'
     Textures(2)=Texture't_generic.iceparticles.icepatch1crc'
     DrawScaleVariance=0.100000
     StartDrawScale=0.250000
     EndDrawScale=0.350000
     TextureScaleX=0.015
     TextureScaleY=0.015
     RotationVariance3d=(Yaw=180,Roll=360)

     UpdateWhenNotVisible=True
     VisibilityRadius=8000.000000
     VisibilityHeight=8000.000000
     bHidden=True
     CollisionRadius=768.000000
     CollisionHeight=64.000000
     Style=STY_Translucent
}
