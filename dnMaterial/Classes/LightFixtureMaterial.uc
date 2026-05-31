//=============================================================================
// LightFixtureMaterial.	Keith Schuler	Sept 07, 2001
//=============================================================================
class LightFixtureMaterial extends dnMaterial;

DefaultProperties
{
     DamageCategoryEffect(0)=(HitEffect=Class'dnParticles.dnBulletWallFX_LightFixtureSpawner')
     DamageCategoryEffect(1)=(HitEffect=Class'dnParticles.dnBulletWallFX_LightFixtureSpawner')
     DamageCategoryEffect(2)=(HitEffect=Class'dnParticles.dnBulletWallFX_LightFixtureSpawner')
     DamageCategoryEffect(8)=(HitEffect=Class'dnParticles.dnBulletWallFX_LightFixtureSpawner')
     FootstepSounds(0)=Sound'dnsMaterials.Floor_Hard.FtStepGen0115'
     FootstepSounds(1)=Sound'dnsMaterials.Floor_Hard.FtStepGen0112'
     FootstepSounds(2)=Sound'dnsMaterials.Floor_Hard.FtStepGen0113'
     FootstepSounds(3)=Sound'dnsMaterials.Floor_Hard.FtStepGen0114'
     FootstepSoundsCount=4
     //FootstepSounds(0)=Sound'dnsMaterials.Mud_Squishy.LeatherMud14'
     //FootstepSoundsCount=1
     //FootstepLandSound=Sound'dnsMaterials.Mud_Squishy.LeatherMud79l'
	 FootstepLandSound=Sound'dnsMaterials.Floor_Hard.FtStepGen0114'
}
