/*-----------------------------------------------------------------------------
    InstagibRifle
-----------------------------------------------------------------------------*/
class InstagibRifle extends SniperRifle;

#exec OBJ LOAD FILE=..\Meshes\c_dnWeapon.dmx

var int             ZoomPower;
var bool            bZoomed;

var bool            bDrawBootup;
var bool            bDrawReload;

var bool            bNeedToCharge, bCharging;

// Sniper overlay graphics.
var texture SniperInnerCircle[3];
var texture SniperVisionOverlay;
var texture SniperZoomLevel[3];
var texture SniperUplink[2];
var texture SniperXYPosition[2];
var smackertexture SniperPitch;
var smackertexture SniperStats[2];
var smackertexture SniperBacteria;
var smackertexture SniperBootUp[2];
var smackertexture SniperLoadBattery;
var texture SniperCompassArrow;
var texture ChargeTextures[13];
var int ChargeLevel;

var sound ActivateSound;

// Muzzle flash!
var SoftParticleSystem Flash;

/*-----------------------------------------------------------------------------
    Damage
-----------------------------------------------------------------------------*/

// Returns the damage values for this hit.
simulated function int GetHitDamage(actor Victim, name BoneName)
{
    local Pawn.EPawnBodyPart BodyPart;
    local int Dmg;
    
    BodyPart = BODYPART_Default;
    if (Pawn(Victim)!=None)
        BodyPart = Pawn(Victim).GetPartForBone(BoneName);

    switch ( BodyPart )
    {
    case BODYPART_Head:
        Dmg = 9920;    // Sniper Damage makes this a full 10000, dumb logic ikr
    case BODYPART_Chest:
    case BODYPART_Stomach:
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
        Dmg = 9900; // thanks to _w4 for the suggestion to originally use 10000
        break;
    }
    
    return Max( Dmg, 1 );
}

function Fire()
{
    // Do the actual hit trace here.
    if ( !ButtonAltFire()) // && AmmoType.UseAmmo(1)
    {
        // Make a firing noise.
        Owner.MakeNoise( Pawn(Owner).SoundDampening*2 );

        // Perform hit logic.
        TraceFire( Owner );

        // Go to the firing state.
        GotoState('Firing');
        StartFiring();
   }
}


DefaultProperties
{
     SniperInnerCircle(0)=Texture'hud_effects.sniperzoom.snp_innercircle1BC'
     SniperInnerCircle(1)=Texture'hud_effects.sniperzoom.snp_innercircle2BC'
     SniperInnerCircle(2)=Texture'hud_effects.sniperzoom.snp_innercircle3BC'
     SniperVisionOverlay=Texture'hud_effects.sniperzoom.sniperblack1BC'
     SniperZoomLevel(0)=Texture'hud_effects.sniperzoom.snpzoom1BC'
     SniperZoomLevel(1)=Texture'hud_effects.sniperzoom.snpzoom10BC'
     SniperZoomLevel(2)=Texture'hud_effects.sniperzoom.snpzoom40BC'
     SniperUplink(0)=Texture'hud_effects.sniperzoom.snpriflelink1BC'
     SniperUplink(1)=Texture'hud_effects.sniperzoom.snpriflelink2BC'
     SniperXYPosition(0)=Texture'hud_effects.sniperzoom.xy_position1BC'
     SniperXYPosition(1)=Texture'hud_effects.sniperzoom.xy_position2BC'
     SniperPitch=SmackerTexture'hud_effects.sniperzoom.heightangle'
     SniperStats(0)=SmackerTexture'hud_effects.sniperzoom.snpstats1bc'
     SniperStats(1)=SmackerTexture'hud_effects.sniperzoom.snpstats2BC'
     SniperBacteria=SmackerTexture'hud_effects.sniperzoom.bacteriadisp1'
     SniperBootUp(0)=SmackerTexture'hud_effects.sniperzoom.snpbootup1BC'
     SniperBootUp(1)=SmackerTexture'hud_effects.sniperzoom.snpbootup2BC'
     SniperLoadBattery=SmackerTexture'hud_effects.sniperzoom.loadbat1BC'
     SniperCompassArrow=Texture'hud_effects.sniperzoom.sniperarrow1BC'
     ChargeTextures(0)=Texture'm_dnWeapon.sniperrifle_lights13BC'
     ChargeTextures(1)=Texture'm_dnWeapon.sniperrifle_lights12BC'
     ChargeTextures(2)=Texture'm_dnWeapon.sniperrifle_lights11BC'
     ChargeTextures(3)=Texture'm_dnWeapon.sniperrifle_lights10BC'
     ChargeTextures(4)=Texture'm_dnWeapon.sniperrifle_lights9BC'
     ChargeTextures(5)=Texture'm_dnWeapon.sniperrifle_lights8BC'
     ChargeTextures(6)=Texture'm_dnWeapon.sniperrifle_lights7BC'
     ChargeTextures(7)=Texture'm_dnWeapon.sniperrifle_lights6BC'
     ChargeTextures(8)=Texture'm_dnWeapon.sniperrifle_lights5BC'
     ChargeTextures(9)=Texture'm_dnWeapon.sniperrifle_lights4BC'
     ChargeTextures(10)=Texture'm_dnWeapon.sniperrifle_lights3BC'
     ChargeTextures(11)=Texture'm_dnWeapon.sniperrifle_lights2BC'
     ChargeTextures(12)=Texture'm_dnWeapon.sniperrifle_lightsBC'
     ChargeLevel=12
     ActivateSound=Sound'dnsWeapn.Energy.LSniperOnLp02'
     AmmoItemClass=Class'dnGame.HUDIndexItem_IGRifle'
     AltAmmoItemClass=class'dnGame.HUDIndexItem_IGRifleAlt'
     CrosshairIndex=12
     AmmoName=Class'IGRifleCell'
     ReloadCount=1
     PickupAmmoCount(0)=1
     bInstantHit=True
     MuzzleFlashOrigin=(Z=6.000000)
     bMultiMode=True
     SAnimFire(0)=(animSeq=FireA,AnimSound=Sound'dnsWeapn.Energy.LSniperFire12')
     SAnimIdleSmall(0)=(AnimChance=0.500000,animSeq=IdleA,AnimRate=1.000000)
     SAnimIdleSmall(1)=(AnimChance=0.500000,animSeq=IdleB,AnimRate=1.000000)
     SAnimIdleLarge(0)=(AnimChance=1.000000,animSeq=IdleC,AnimRate=1.000000)
     IdleAnim=(animSeq=T_SniperIdle,AnimRate=1.000000,AnimTween=0.100000,AnimChan=WAC_Top,animLoop=True)
     FireAnim=(animSeq=T_SniperFire,AnimRate=1.000000,AnimTween=0.100000,AnimChan=WAC_Top)
     ReloadLoopAnim=(animSeq=T_SniperReload,AnimRate=1.000000,AnimTween=0.100000,AnimChan=WAC_Top)
     bUseMuzzleAnchor=True
     AutoSwitchPriority=9
     dnCategoryPriority=3
     Icon=Texture'hud_effects.Inventory.mitem_sniper2'
     PickupIcon=Texture'hud_effects.ingame_hud.am_sniper'
     PlayerViewOffset=(X=0.400000,Y=-0.003840,Z=-9.000000)
     PlayerViewMesh=DukeMesh'c_dnWeapon.SniperGun'
     PlayerViewScale=0.100000
     PickupViewMesh=DukeMesh'c_dnWeapon.w_snipergun'
     ThirdPersonMesh=DukeMesh'c_dnWeapon.w_snipergun'
     PickupSound=Sound'a_inventory.Items.WeaponPickup'
     LodMode=LOD_Disabled
     ItemName="Instagib Rifle"
     CollisionRadius=18.000000
     CollisionHeight=6.000000
     TraceHitCategory=TH_LaserBurn
     TraceDamageType=Class'IGRifleLaserDamage'
     Mesh=DukeMesh'c_dnWeapon.w_snipergun'
}
