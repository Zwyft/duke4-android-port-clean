//=======================================================================================================
// Pistol   Created By Brandon Reinhart
//
// Changelog:
//	   10/25/2022 - Add tracehit - Futuretime23
//	   11/09/2022 - Fixed default properties so Pistol is black for NPCs but Gold for Duke -LiquidOtacon
//=======================================================================================================
class Pistol extends dnWeapon;

#exec OBJ LOAD FILE=..\Meshes\c_dnWeapon.dmx
#exec OBJ LOAD FILE=..\Sounds\dnsWeapn.dfx
#exec OBJ LOAD FILE=..\Textures\m_dnWeapon.dtx

var()			float				SustainedRefireTime;
var transient	bool				bReFireState;
var transient	bool				bReFireReady;
var transient	bool				bReFireDone;
var				actor				FireOffsetMarker;
var				float				LastRefireTime;

var				texture				PistolClips[3];

var(Animation) WAMEntry				SAnimFireHP[4];
var(Animation) WAMEntry				SAnimFireAP[4];



/*-----------------------------------------------------------------------------
	Initialization
-----------------------------------------------------------------------------*/

// Eh.  Eh...,makes the weapon gold if yer Duke.
function MakeDesertEagle()
{
    if ( PlayerPawn(Instigator) != None )
    {
        PickupViewMesh = DukeMesh'c_dnWeapon.w_pistol';
        ThirdPersonMesh = DukeMesh'c_dnWeapon.w_pistol';
    }
}
function BecomePickup()
{
    MakeDesertEagle();
    Super.BecomePickup();
}

function BecomeItem()
{
    MakeDesertEagle();
    Super.BecomeItem();
}

simulated function SpawnShell(vector Loc, vector Vel)
{
	local int pIndex;
	local SoftParticleSystem.Particle p;
	local SoftParticleSystem.Particle newp;
	local vector X,Y,Z;

	if (ShellMaster==None)
	{
		ShellMaster = spawn(class'dnShellCaseMaster', Pawn(Owner), '', Owner.Location);
		
		ShellMaster.Mesh = Mesh'M16Shell';
        ShellMaster.BounceSound = Sound'dnsWeapn.pistol.PShellPing1';
		ShellMaster.StartDrawScale = 0.65;
		ShellMaster.EndDrawScale = 0.65;
		
	}
	pIndex = ShellMaster.SpawnParticle(1);
	if (pIndex!=-1)
	{
		ShellMaster.GetParticle(pIndex, p);
		p.Location = Loc;
		p.Velocity = Vel;
		p.RotationVelocity3D = RotRand();
		p.RotationVelocity3D.Pitch = FRand()*200000.0 - 100000.0;
		p.RotationVelocity3D.Yaw = FRand()*200000.0 - 100000.0;
		p.RotationVelocity3D.Roll = FRand()*200000.0 - 100000.0;
		ShellMaster.SetParticle(pIndex, p);
		
	}
	ShellMaster=None;
}
//Hacked in shell casings -W4S9
simulated function ShootShell()
{
	local shotgunshell s;
	local vector realLoc;
	local vector X,Y,Z;
	local SoftParticleSystem.Particle p;


	if (GetStateName() == 'Reloading')
		return;

	realLoc = Owner.Location + CalcDrawOffset();
	GetAxes(Pawn(Owner).ViewRotation,X,Y,Z);
		SpawnShell(
			realLoc + (ShellOffset.X)*X + (ShellOffset.Y)*Y + (ShellOffset.Z)*Z,
			((FRand()*0.2+0.3)*X + (FRand()*0.3+0.3)*Y + (FRand()*0.4+0.7) * Z)*80
		);
		spawn(class'dnParticles.dnMuzzlePistolSmoke', Pawn(Owner),'',realLoc + (FireOffset.X+25)*X + (FireOffset.Y+7)*Y + (FireOffset.Z-1)*Z);
		
	return;

}


/*-----------------------------------------------------------------------------
	Damage & Tracing
-----------------------------------------------------------------------------*/

// Returns the damage values for this hit.
simulated function int GetHitDamage( actor Victim, name BoneName )
{
    local Pawn.EPawnBodyPart BodyPart;
	local float Dmg;
    
    BodyPart = BODYPART_Default;
    if (Pawn(Victim)!=None)
		BodyPart = Pawn(Victim).GetPartForBone( BoneName );

	switch(BodyPart)
	{
	case BODYPART_Head:
		if (PlayerPawn(Owner)!=None)
			Dmg = 20.0;
		else 
			Dmg = 10.0;
		break;
	case BODYPART_Chest:
	case BODYPART_Stomach:
		Dmg = 8.0;
		break;
	case BODYPART_Crotch:
	case BODYPART_ShoulderLeft:
	case BODYPART_ShoulderRight:
	case BODYPART_KneeLeft:
	case BODYPART_KneeRight:
	case BODYPART_Default:
	case BODYPART_HandLeft:
	case BODYPART_HandRight:
	case BODYPART_FootLeft:
	case BODYPART_FootRight:
		Dmg = 6.0;
		break;
	}

	// Mutliply by ammo type multiplier.
	Dmg *= AmmoType.GetModeDamageMultiplier();

	// Multiply by weapon third person scale for the shrinkray effect.
//	Dmg *= ThirdPersonScale;
	
	// JC: Temp
	if (PlayerPawn( Owner ) != None)
		return Max( int(Dmg), 1 );
	else
		return Max( int(Dmg * 1.33), 1 );
}

/*
// Does tracefire, but adds some error.
simulated function TraceFire( Actor HitInstigator, 
				    optional float HorizError, optional float VertError, 
					optional bool bDontPenetrate, optional bool bEffectsOnly,
					optional bool bNoActors, optional bool bNoMeshAccurate,
					optional bool bNoCreationSounds )
{
	local float AccMod;

	AccMod = 0.02 + AmmoType.GetModeAccuracyModifier();
	Super.TraceFire( HitInstigator, HorizError+AccMod, VertError+AccMod, bDontPenetrate, bEffectsOnly, bNoActors, bNoMeshAccurate, bNoCreationSounds );
	ShootShell();
}
*/

// Trace fire performs a tracehit.
// Child classes that use this need to implement GetTraceFireSegment()
simulated function TraceFire( Actor HitInstigator, 
				    optional float HorizError, optional float VertError, 
					optional bool bDontPenetrate, optional bool bEffectsOnly,
					optional bool bNoActors, optional bool bNoMeshAccurate,
					optional bool bNoCreationSounds )
{
	local Actor HitActor;
	local vector Direction;
	local vector StartTrace, EndTrace, BeamStart;
	local vector HitLocation, HitNormal;
	local vector BackHitLocation, BackHitNormal;
	local vector HitMeshBarys;
	local int HitMeshTri, HitSurfaceIndex;
	local name HitMeshBone;
	local texture HitMeshTex;
	local PointRegion HitRegion;
	local class<Material> HitMat;
	local float MaxMaterialWidth;
	local int	i;
	local float AccMod;
	local bool  ArmorMod;
	
	ArmorMod = AmmoType.ArmorPiercing();
	
	AccMod = 0.02 + AmmoType.GetModeAccuracyModifier();
	
	ShootShell();
	
	if ( !Level.GRI.bMeshAccurateHits )
		bNoMeshAccurate = true;

	// Get the segment we should trace along.
	GetTraceFireSegment( StartTrace, EndTrace, BeamStart, HorizError+AccMod, VertError+AccMod );

	// Determine the unit direction of the trace.
	Direction = Normal( EndTrace - StartTrace );

	// Trace out to see what we hit.
	HitActor = Trace( 
		HitLocation, HitNormal, EndTrace, StartTrace, !bNoActors, ,
		!bNoMeshAccurate, HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex
		);

	// Hit whatever we hit.
	if ( (HitActor != None) && !bEffectsOnly )
		TraceHit( 
			StartTrace, EndTrace, HitActor, HitLocation, HitNormal, 
			HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex, HitInstigator, BeamStart
			);

	// JEP... Glass is penetrable, so keep going... (penetrate up to 4 pieces of glass (counting the first)
	if (HitActor != None && HitActor.IsA('BreakableGlass'))
	{
		MaxMaterialWidth = 5;
		
		for (i=0; i<3; i++)
		{
			StartTrace = HitLocation + (Direction * MaxMaterialWidth);
			
			//if ((StartTrace Dot Direction) > EndDist)		// EndDist = (EndTrace Dot Direction);
			//	break;
			
			HitRegion = GetPointRegion( StartTrace );

			//if (HitRegion.Zone == Level )
			if (HitRegion.iLeaf == -1)
				break;		// If we inside the level, then just stop

			// Find out what we hit on the other side of the glass
			HitActor =	Trace
						( 
							HitLocation, HitNormal, EndTrace, StartTrace, !bNoActors, ,
							!bNoMeshAccurate, HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex 
						);

			if (HitActor == None)
				break;		// If we didn't hit anything, then stop
		
			// Hit whatever we hit.
			TraceHit
			(
				StartTrace, EndTrace, HitActor, HitLocation, HitNormal, 
				HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex, HitInstigator, BackHitLocation + Direction
			);

			if (!HitActor.IsA('BreakableGlass'))
				break;		// If we didn't hit another piece of glass, then stop
		}
	}
	// ...JEP

	// Find the material if we hit a brush.
	if ( (HitActor != None) && ((HitActor == Level) || HitActor.IsA('Mover')) )
		HitMat = TraceMaterial( EndTrace, StartTrace, HitSurfaceIndex );

	// Hit the material.
	if ( (HitMat != None) && (Level.NetMode != NM_DedicatedServer) )
		HitMaterial( HitMat, TraceHitCategory, HitLocation, HitNormal, !bNoCreationSounds, HitSurfaceIndex );

	// If the material is penetrable, then see if we can penetrate it.
	if ( (HitMat != none) && (HitMat.default.bPenetrable) && !bDontPenetrate && (Level.NetMode != NM_Client) )
	{
		MaxMaterialWidth = 33;
		StartTrace = HitLocation + (Direction * MaxMaterialWidth);
		HitRegion = GetPointRegion( StartTrace );
		
		//if ( HitRegion.Zone != Level )
		if (HitRegion.iLeaf != -1)
		{
			// Ok, now reverse trace the way we came to leave a bullet mark on the other side.
			HitActor = Trace( BackHitLocation, BackHitNormal, HitLocation, StartTrace, true );

			// Hit whatever we hit. ! This hit may not be necessary.
			if ( (HitActor != None) && !bEffectsOnly )
				TraceHit(
					StartTrace, HitLocation, HitActor, BackHitLocation, BackHitNormal, 
					HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex, HitInstigator, StartTrace
					);

			// Find the material if we hit a brush.
			if ( (HitActor != None) && ((HitActor == Level) || HitActor.IsA('Mover')) )
			{
				// Get the material for this surface.
				HitMat = TraceMaterial( HitLocation, StartTrace, HitSurfaceIndex );

				// Hit the material.
				if ( (HitMat != none) && (Level.NetMode != NM_DedicatedServer) )
					HitMaterial( HitMat, TraceHitCategory, BackHitLocation, BackHitNormal, !bNoCreationSounds, HitSurfaceIndex );

				// Ok, pick up again on the other side of the wall.
				HitActor = Trace( HitLocation, HitNormal, EndTrace, BackHitLocation + Direction, !bNoActors, ,
					!bNoMeshAccurate, HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex );

				// Hit whatever we hit.
				if ( (HitActor != None) && !bEffectsOnly )
					TraceHit(
						BackHitLocation + Direction, EndTrace, HitActor, HitLocation, HitNormal, 
						HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex, HitInstigator, BackHitLocation + Direction
						);

				// Hit all the way through.
				if ( (HitActor != None) && ((HitActor == Level) || HitActor.IsA('Mover')) )
				{
					HitMat = TraceMaterial( EndTrace, BackHitLocation + Direction, HitSurfaceIndex );
					if ( (HitMat != none) && (Level.NetMode != NM_DedicatedServer) )
						HitMaterial( HitMat, TraceHitCategory, HitLocation, HitNormal, !bNoCreationSounds, HitSurfaceIndex );
				}
			} // If we didn't hit the level, an actor blocked the shot.
		} // If the HitRegion.Zone is the Level, we hit the void.
	} // If we didn't penetrate, we didn't penetrate.
	
	if  ( ( ArmorMod ) && (HitActor != None && HitActor.IsA('EDFShield') || HitActor.IsA('RiotShield') ) )
	{	 
		MaxMaterialWidth = 5;
		
		for (i=0; i<3; i++)
		{
			StartTrace = HitLocation + (Direction * MaxMaterialWidth);
			
			//if ((StartTrace Dot Direction) > EndDist)		// EndDist = (EndTrace Dot Direction);
			//	break;
			
			HitRegion = GetPointRegion( StartTrace );

			//if (HitRegion.Zone == Level )
			if (HitRegion.iLeaf == -1)
				break;		// If we inside the level, then just stop

			// Find out what we hit on the other side of the glass
			HitActor =	Trace
						( 
							HitLocation, HitNormal, EndTrace, StartTrace, !bNoActors, ,
							!bNoMeshAccurate, HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex 
						);

			if (HitActor == None)
				break;		// If we didn't hit anything, then stop
		
			// Hit whatever we hit.
			TraceHit
			(
				StartTrace, EndTrace, HitActor, HitLocation, HitNormal, 
				HitMeshTri, HitMeshBarys, HitMeshBone, HitMeshTex, HitInstigator, BackHitLocation + Direction
			);

			if (!HitActor.IsA('EDFShield') || !HitActor.IsA('RiotShield') )
				break;		// If we didn't hit another piece of glass, then stop
		}
	}
}

/*-----------------------------------------------------------------------------
	Animation Events
-----------------------------------------------------------------------------*/

// Modified so that we have different skins depending on what kind of clip we are using.
simulated function WpnFire( optional bool noWait )
{
	local WAMEntry entry;

	// Play the animation.
	if ( AmmoType.AmmoMode == 2 )
		ActiveWAMIndex = GetRandomWAMEntry( SAnimFireAP, entry );
	else if ( AmmoType.AmmoMode == 1 )
		ActiveWAMIndex = GetRandomWAMEntry( SAnimFireHP, entry );
	else
		ActiveWAMIndex = GetRandomWAMEntry( SAnimFire, entry );
	PlayWAMEntry( entry, false, 'None' );

    if ( !bDontPlayOwnerAnimation )
        Pawn(Owner).WpnPlayFire();

    WeaponState = WS_FIRE;

	// Increment the fire Impulse so the clients know that this weapon has fired
    WeaponFireImpulse++;

	// Do client side effects that are animation driven.
	ClientSideEffects();

    bDontPlayOwnerAnimation = false;
}

// Modified so that we have different skins depending on what kind of clip we are using.
simulated function WpnReload( optional bool noWait )
{
	MultiSkins[3] = PistolClips[AmmoType.AmmoMode];

	Super.WpnReload(noWait);
}



DefaultProperties
{
	SAnimActivate(0)=(AnimSound=Sound'dnsWeapn.pistol.PActivate1')
	SAnimFire(0)=(AnimChance=1.000000,animSeq=FireA,AnimRate=0.900000,AnimSound=Sound'dnsWeapn.pistol.GunFire055')
	SAnimFireHP(0)=(AnimChance=1.000000,animSeq=FireA,AnimRate=0.900000,AnimSound=Sound'dnsWeapn.pistol.HPFire')
	SAnimFireAP(0)=(AnimChance=1.000000,animSeq=FireA,AnimRate=0.900000,AnimSound=Sound'dnsWeapn.pistol.ArmorPierceFire01')
	SAnimFireStop(0)=(AnimChance=1.000000,animSeq=FireEndA,AnimRate=1.000000,AnimTween=0.070000)
	SAnimReload(0)=(AnimChance=0.900000,animSeq=Reload,AnimRate=1.3)
	SAnimReload(1)=(AnimChance=0.100000,animSeq=ReloadB,AnimRate=1.3)
	SAnimIdleSmall(0)=(AnimChance=0.500000,animSeq=IdleA,AnimRate=0.750000,AnimTween=0.100000)
	SAnimIdleSmall(1)=(AnimChance=0.500000,animSeq=IdleB,AnimRate=0.750000,AnimTween=0.100000)
	SAnimIdleLarge(0)=(AnimChance=0.500000,animSeq=IdleC,AnimRate=1.000000)
	SAnimIdleLarge(1)=(AnimChance=0.500000,animSeq=IdleD,AnimRate=1.000000)

	PistolClips(0)=texture'm_dnWeapon.goldclip1BC'
	PistolClips(1)=texture'm_dnWeapon.goldclip_blue1B'
	PistolClips(2)=texture'm_dnWeapon.goldclip_red1BC'

	SustainedRefireTime=5.000000
	AmmoName=Class'dnGame.pistolClip'
	AmmoLoaded=15
	ReloadCount=15
	PickupAmmoCount=45
	bInstantHit=true
	bAltInstantHit=True
	FireOffset=(X=0.0,Y=-0.83,Z=-5.6)
	AIRating=0.900000
	AutoSwitchPriority=3
	PlayerViewOffset=(X=2.0,Y=0.225,Z=-9.0)
	PlayerViewScale=0.1
	PlayerViewMesh=DukeMesh'c_dnWeapon.pistol'
	PickupViewMesh=DukeMesh'c_dnWeapon.w_pistol_black'
	ThirdPersonMesh=DukeMesh'c_dnWeapon.w_pistol_black'
	PickupSound=Sound'a_inventory.Items.WeaponPickup'
	Icon=Texture'hud_effects.mitem_deagle'
	PickupIcon=Texture'hud_effects.am_deserteagle'
	AnimRate=4.000000
	Mesh=DukeMesh'c_dnWeapon.w_pistol_black'
	SoundRadius=64
	SoundVolume=200
	CollisionHeight=6.0
	CollisionRadius=18.0
	Mass=1.000000

	AltAmmoItemClass=class'HUDIndexItem_PistolAlt'
	AmmoItemClass=class'HUDIndexItem_Pistol'
	bMultiMode=true

    RunAnim=(AnimSeq=A_Run,AnimChan=WAC_All,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    FireAnim=(AnimSeq=T_Pistol2HandFire,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)
    IdleAnim=(AnimSeq=T_Pistol2HandIdle,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    ReloadLoopAnim=(AnimSeq=T_Pistol2HandReload,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)
    CrouchIdleAnim=(AnimSeq=T_CrchIdle_Pistol,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    CrouchWalkAnim=(AnimSeq=A_CrchWalk_Pistol,AnimChan=WAC_All,AnimRate=1.0,AnimTween=0.1,AnimLoop=true)
    CrouchFireAnim=(AnimSeq=T_CrchFire_Pistol,AnimChan=WAC_Top,AnimRate=1.0,AnimTween=0.1,AnimLoop=false)

	MuzzleFlashOrigin=(X=18,Y=0,Z=-3)
	MuzzleFlashClass=class'PistolFlash'
	MuzzleFlashSprites(0)=texture'm_dnWeapon.pistolflash1aRC'
	MuzzleFlashSprites(1)=texture'm_dnWeapon.pistolflash1bRC'
	MuzzleFlashSprites(2)=texture'm_dnWeapon.pistolflash1cRC'
	MuzzleFlashSprites(3)=texture'm_dnWeapon.pistolflash1dRC'
	MuzzleFlashSprites(4)=texture'm_dnWeapon.pistolflash1eRC'
	MuzzleFlashSprites(5)=texture'm_dnWeapon.pistolflash1fRC'
	NumFlashSprites=6
	SpriteFlashX=530.0
	SpriteFlashY=430.0
	MuzzleFlashScale=2.0
	UseSpriteFlash=true

	NotifySounds(0)=sound'dnsWeapn.pistol.PClipEject1'
	NotifySounds(1)=sound'dnsWeapn.pistol.PClipIns1'
	NotifySounds(2)=sound'dnsWeapn.pistol.PSlideBack1'
	ShellBounceSound=sound'dnsWeapn.pistol.PShellPing1'

	bDropShell=true
	ShellOffset=(X=15.0,Y=6.5,Z=-10.0)
	ShellVelocity=(X=0.3,Y=0.6,Z=0.6)
	bBoneDamage=true

	ItemName="Desert Eagle"

	dnInventoryCategory=1
	dnCategoryPriority=0

	LodMode=LOD_Disabled

	bTraceHitRicochets=true
	bBeamTraceHit=true

	bFireStart=false
	bFireStop=true
	bInterruptFire=true

	CrosshairIndex=11

	bFireIgnites=true
	TraceDamageType=class'PistolDamage'
	bUseMuzzleAnchor=true
}
