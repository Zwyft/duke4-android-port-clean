class EDFMinigunRPG extends EDFMinigun;

//Nothing too fancy here, just override some models and SFX

function PlayFireStart()
{
	PlayAnim( 'FireStart' );
	PlaySound( sound'FTBarrelOpen', SLOT_Talk );
	bReadyToFire = true;
}

function PlayFireStop()
{

		bReadyToFire = false;
		LoopAnim( 'OffIdle' );
		PlaySound( sound'FTBarrelClose', SLOT_Talk );
}
DefaultProperties
{
Mesh=DukeMesh'w_rpg'
}