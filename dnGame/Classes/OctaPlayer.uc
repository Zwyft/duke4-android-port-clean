//=============================================================================
// OctaPlayer
// Created by: Brandon Reinhart
// Edited by: Raimbow
// Edited on: 1/9/2023
//
// Changelog:
//	   1/9/2023 - Fixed OctaPlayer not working
//=============================================================================
class OctaPlayer extends DukePlayer;

event PostBeginPlay()
{
	Super.PostBeginPlay();
	SetPlayerSpeed( 0.5 );
}

function StartWalk()
{
	Super.StartWalk();	
	SetPhysics( PHYS_Flying );	
}

function ClientRestart()
{
	Super.ClientRestart();

	// OctaPlayer is flying!
	SetControlState( CS_Flying );
}

function PlayTurning( float Yaw )
{
	// No turning anim needed
}

function PlayUpdateRotation( int Yaw )
{
	// No turning anim needed
}

function PlayFlying()
{
	PlayAllAnim( 'RUN_F',,0.1,true );
}

function PlayWaiting()
{
	if ( FRand() > 0.5 )
		PlayAllAnim( 'IDLEA',,0.1,true );
	else
		PlayAllAnim( 'IDLEB',,0.1,true );
}

function PlayToWaiting( float TweenTime )
{
	if ( FRand() > 0.5 )
		PlayAllAnim( 'IDLEA',,TweenTime,true );
	else
		PlayAllAnim( 'IDLEB',,TweenTime,true );
}

function PlayDying( class<DamageType> DamageType, vector HitLoc )
{
	PlayAllAnim( 'DeathA',,0.1, false );
}

function WpnPlayActivate()
{
}

DefaultProperties
{
	maxHealth=200
	bCanFly=True
	AbdomenRotationScale=-0.200000
	PelvisRotationScale=-0.500000
	ChestRotationScale=-0.500000
	Health=200
	ImmolationClass="dnGame.dnPawnImmolation_Octabrain"
	CollisionRadius=32.000000
	CollisionHeight=51.000000
	Mesh=DukeMesh'c_characters.Octobrain'
}