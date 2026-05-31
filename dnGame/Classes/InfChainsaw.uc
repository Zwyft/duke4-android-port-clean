class InfChainsaw extends DukeChainsaw;

function Fire()
{
	// Force reload if we are waiting for it.
	if ( bMultiMode && (ReloadTimer > 0.0) && PlayerPawn( Owner ) != None )
	{
		Reload();
		return;
	}

    if ( (AmmoName == None) || (AmmoType.UseAmmo(1)) )
    {
		// Do firing animation & firing state.
		bAltFiring = false;
		GotoState('Firing');
		StartFiring();
		ClientFire();

		// Perform hit logic.
        if ( bInstantHit )
		{
			Owner.MakeNoise( Pawn(Owner).SoundDampening );
            if( !bOwnerFire )
				TraceFire( Owner, 0.0, 0.0, !bWeaponPenetrates );
			else
				Owner.TraceFire( Owner, 0.0, 0.0, !bWeaponPenetrates );
		}
		else
		{
			if ( bShrunkProjectile && (ThirdPersonScale < 0.5) && (ShrunkProjectileClass != None) )
	            ProjectileFire( ShrunkProjectileClass, ProjectileSpeed, false, FireOffset );
			else if ( ProjectileClass != None )
	            ProjectileFire( ProjectileClass, ProjectileSpeed, false, FireOffset );
		}

		// Check to see if we ignited the area.
		CheckForAreaIgnition( bFireIgnites );
    }
}

DefaultProperties{
    AmmoName=Class'InfChainFuel'
    PickupAmmoCount(0)=200
}
