//=============================================================================
// EDFSpeechCoordinator   Edited by _w4s9
// Changelog;
//      9/25/2022 - This class is now generalized. 
//					Each child class has an updated auto state to initalize -
//					the proper voice on level start.
//					To add a new voice type. Create a new enum value in -
//					HumanNPC's SpeechCoordinationVoice variable -
//					then override the auto state in your -
//					new child class with the new VoiceType conditional. 
//      9/25/2022 - Re-Enabled unused EDF Voice lines
//      11/4/2022 - Disable Request sounds when a Pawn is freezed
//=============================================================================
class EDFSpeechCoordinator extends Info;

#exec OBJ LOAD FILE=..\sounds\a_edf.dfx

var() sound		Acquisition[ 16 ];
var() sound		Hunting[ 16 ];
var() sound		Idling[ 16 ];
var() sound		Pain[ 16 ];
var() sound		PinDownFire[ 16 ];
var() sound		RangedAttack[ 16 ];
var() sound		Retreating[ 16 ];
var() sound		SeeTeamDeath[ 16 ];
var() sound		GrenadeAlert[ 16 ];
var() sound		CoverPoint[ 16 ];
var() sound		KilledDuke[ 16 ];
var() sound		CoverReached[ 16 ];
var() sound		Death[4];
var() sound 	Panic[4];
var() sound 	SeeEnemy[16];

var sound LastAcquisitionSound;
var sound LastRangedAttackSound;
var sound LastHuntingSound;
var sound LastPainSound;
var sound LastSeeTeamDeathSound;
var sound LastCoverPointSound;
var sound LastKilledDukeSound;
var sound LastPinDownFireSound;
var sound LastCoverReachedSound;
var sound LastIdlingSound;
var sound LastDeathSound;
var sound LastPanicSound;
var sound LastSeeEnemySound;

var bool bOccupied;
var float VoicePitch;

struct SGruntList
{
	var	  Pawn			HumanNPC;
	var   sound			LastSoundPlayed;
	var	  float			LastSoundTime;
	var   float			VoicePitch;
	var	  float			DefaultVoicePitch;
};

var SGruntList GruntList[ 32 ];
const TimeBetweenSounds = 6;

function PostBeginPlay()
{
//	log( "---- "$self$" has been created." );
}

function bool IsOccupied()
{
	return bOccupied;
}

function AddGrunt( Pawn aGrunt )
{
	local int i;

	for( i = 0; i <= 31; i++ )
	{
		if( GruntList[ i ].HumanNPC == None )
		{
			//log( "--- "$self$" inserting Grunt "$aGrunt$" to slot "$i );
			GruntList[ i ].HumanNPC = aGrunt;
			GruntList[ i ].VoicePitch = RandRange( 0.78, 1.0 );
			GruntList[ i ].DefaultVoicePitch = GruntList[ i ].VoicePitch;
			HumanNPC( aGrunt ).SpeechCoordinator = self;
			break;
		}
	}
}

function RemoveGrunt( Pawn aGrunt )
{
	local int i;

	for( i = 0; i <= 31; i++ )
	{
		if( aGrunt == GruntList[ i ].HumanNPC )
		{
			GruntList[ i ].HumanNPC			= None;
			GruntList[ i ].LastSoundPlayed	= None;
			GruntList[ i ].LastSoundTime	= 0;
			GruntList[ i ].VoicePitch		= 0;
			break;
		}
	}
}

function int GetGruntIndex( Pawn aGrunt )
{
	local int i;

	for( i = 0; i <= 31; i++ )
	{
		if( aGrunt == GruntList[ i ].HumanNPC )
		{
			return i;
		}
	}
}

function RequestSound( HumanNPC aGrunt, name SoundType )
{
	local int i;
	
	// Do not use speech coordinator if this Pawn has requested it
	if( !aGrunt.bUseSpeechCoordination )
		return;

	//Do not play death sounds if we are freezed.
	if ( aGrunt.bFrozen )
		return;

	if( aGrunt.DrawScale < 0.5 )
		GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch = 1.5;
	else
		GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch = GruntList[ GetGruntIndex( aGrunt ) ].DefaultVoicePitch;

	for( i = 0; i <= 31; i++ )
	{
		if( aGrunt == GruntList[ i ].HumanNPC )
		{
			//log( "Level.TimeSeconds: "$Level.TimeSeconds );
			//log( "LastSoundTime: "$GruntList[ i ].LastSoundTime );
			if( bOccupied || ( SoundType != 'Death' && SoundType != 'KilledDuke' && SoundType != 'Pain' && SoundType != 'SeeTeamDeath' && ( Level.TimeSeconds - GruntList[ i ].LastSoundTime ) < aGrunt.TimeBetweenSounds ) )
			{
				//log( "RequestSound aborting." );
				return;
			}
			else
			{
				bOccupied = true;

				//log( "SoundType: "$SoundType );
				if( SoundType == 'Hunting' )
				{
					PlayHuntingSound( aGrunt );
				}
				else if( SoundType == 'CoverPoint' )
				{
					PlayCoverPointSound( aGrunt );
				}
				else if ( SoundType == 'Panic' )
				{
				PlayPanicSound(aGrunt);
				}
				else if( SoundType == 'Death' )
				{
					PlayDeathSound( aGrunt );
				}
				else if( SoundType == 'CoverReached' )
				{
					PlayCoverReachedSound( aGrunt );
				}

				else if( SoundType == 'Pain' )
				{
					PlayPainSound( aGrunt );
				}
				else if( SoundType == 'Acquisition' ) 
				{
					PlayAcquisitionSound( aGrunt );
				}
				else if( SoundType == 'Hunting' )
				{
					PlayHuntingSound( aGrunt );
				}
				else if( SoundType == 'Idling' )
					PlayIdlingSound( aGrunt );

				else if( SoundType == 'RangedAttack' )
				{
					//log( "Playing RangedAttack sound" );
					PlayRangedAttackSound( aGrunt );
				}
				else if( SoundType == 'SeeTeamDeath' )
				{
					PlaySeeTeamDeathSound( aGrunt );
				}
				else if( SoundType == 'KilledDuke' )
				{
					PlayKilledDukeSound( aGrunt );
				}
				else if( SoundType == 'PinDownFire' ) 
				{
					PlayPinDownFireSound( aGrunt );
				}
				else if( SoundType == 'SeeEnemy')
				{
					PlaySeeEnemySound(aGrunt);
				}
			}
			break;
		}
	}
	bOccupied = false;
}
function PlaySeeEnemySound( Pawn aGrunt )
{
	local int i;

	for( i = 0; i <= 15; i++ )
	{
		if( Panic[ i ] != None && Panic[ i ] != LastPanicSound  )
		{
//			log( "Playing sound "$PinDownFire[ i ] );
//			log( "Last PinDownFireSound was "$LastPinDownFireSound );
			aGrunt.PlaySound( SeeEnemy[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,,, true ); //, SLOT_None, aGrunt.SoundDampening * 0.95, true,,, true );
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = SeeEnemy[ i ];
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
			LastSeeEnemySound = SeeEnemy[ i ];
			break;
		}
	}
}
function PlayPanicSound( Pawn aGrunt )
{
	local int i;

	for( i = 0; i <= 15; i++ )
	{
		if( Panic[ i ] != None && Panic[ i ] != LastPanicSound  )
		{
//			log( "Playing sound "$PinDownFire[ i ] );
//			log( "Last PinDownFireSound was "$LastPinDownFireSound );
			aGrunt.PlaySound( Panic[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true ); //, SLOT_None, aGrunt.SoundDampening * 0.95, true,,, true );
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = Panic[ i ];
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
			LastPanicSound = Panic[ i ];
			break;
		}
	}
}
function PlayDeathSound( Pawn aGrunt )
{
	local int i;

	for( i = 0; i <= 15; i++ )
	{
		if( Death[ i ] != None && Death[ i ] != LastDeathSound  )
		{
//			log( "Playing sound "$PinDownFire[ i ] );
//			log( "Last PinDownFireSound was "$LastPinDownFireSound );
			aGrunt.PlaySound( Death[ i ], SLOT_None, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true ); //, SLOT_None, aGrunt.SoundDampening * 0.95, true,,, true );
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = Death[ i ];
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
			LastDeathSound = Death[ i ];
			break;
		}
	}
}
function PlayPinDownFireSound( Pawn aGrunt )
{
	local int i;

	for( i = 0; i <= 15; i++ )
	{
		if( PinDownFire[ i ] != None && PinDownFire[ i ] != LastPinDownFireSound  )
		{
//			log( "Playing sound "$PinDownFire[ i ] );
//			log( "Last PinDownFireSound was "$LastPinDownFireSound );
			aGrunt.PlaySound( PinDownFire[ i ], SLOT_Talk, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true ); //, SLOT_None, aGrunt.SoundDampening * 0.95, true,,, true );
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = PinDownFire[ i ];
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
			LastPinDownFireSound = PinDownFire[ i ];
			break;
		}
	}
}

function PlayIdlingSound( Pawn aGrunt )
{
	local int i;
	local int IdlingCount;
	local HumanNPC mygrunt;
	
	//IdlingCount = GetSoundCount( 'Idling' );
	//log( "Idling Count is: "$IdlingCount );
	i = Rand( IdlingCount );
	//log( "CHOSE: "$Idling[ i ] );

	if( Idling[ i ] != None )
	{
		if(HumanNPC(aGrunt).bIdleChatter)
		aGrunt.PlaySound( Idling[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = Idling[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastIdlingSound = Idling[ i ];
	}
}

function PlayKilledDukeSound( Pawn aGrunt )
{
	local int i;
	local int KilledDukeCount;

	KilledDukeCount = GetSoundCount( 'KilledDuke' );

	i = Rand( KilledDukeCount );

	if( KilledDuke[ i ] != None )
	{
		aGrunt.PlaySound( KilledDuke[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = KilledDuke[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastKilledDukeSound = KilledDuke[ i ];
	}
}


/*function PlayPainSound( Pawn aGrunt )
{
	local int i;

	//log( "PlayPainSound" );
	for( i = 0; i <= 15; i++ )
	{
		if( Pain[ i ] != None && Pain[ i ] != LastPainSound  )
		{
			//log( "Playing sound "$Pain[ i ] );
			aGrunt.PlaySound( Pain[ i ],, aGrunt.SoundDampening * 0.96, true,,GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true ); //, SLOT_None, aGrunt.SoundDampening * 0.95, true,, VoicePitch, true );
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = Pain[ i ];
			GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
			LastPainSound = Pain[ i ];
			break;
		}
	}
}*/
	
function int GetSoundCount( name SoundType )
{
	local int i;
	local int Count;

	if( SoundType == 'CoverReached' )
	{
		for( i = 0; i <= 15; i++ )
		{
			if( CoverReached[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'CoverPoint' )
	{
		for( i = 0; i <= 15; i++ )
		{
			if( CoverPoint[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'Pain' )
	{
		for( i = 0; i <= 15; i++ )
		{
			if( Pain[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'Hunting' )
	{
		for( i = 0; i <= 15; i++ )
		{
			log( "Hunting[ "$i$" ] is "$Hunting[ i ] );
			if( Hunting[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'SeeTeamDeath' )
	{
		for( i = 0; i <= 15; i++ )
		{
			if( SeeTeamDeath[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'Idling' )
	{
		for( i = 0; i <= 15; i++ )
		{
			if( Idling[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'KilledDuke' )
	{
		for( i = 0; i <= 15; i++ )
		{
			if( KilledDuke[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'Acquisition' )
	{
		for( i = 0; i <= 15; i++ )
		{
			if( SeeTeamDeath[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'RangedAttack' )
	{
		for( i = 0; i <= 15; i++ )
		{
			log( "* Checking: "$RangedAttack[ i ] );
			if( RangedAttack[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'Death' )
	{
		for( i = 0; i <= 15; i++ )
		{
			log( "* Checking: "$RangedAttack[ i ] );
			if( Death[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}
	else if( SoundType == 'Panic' )
	{
		for( i = 0; i <= 15; i++ )
		{
			log( "* Checking: "$RangedAttack[ i ] );
			if( Panic[ i ] != None )
			{
				Count++;
			}
			else
				break;
		}
	}

	return Count;
}

function PlayHuntingSound( Pawn aGrunt )
{
	local int i;
	local int HuntSoundCount;
	//log( "PlayHuntingSound" );

	HuntSoundCount = GetSoundCount( 'Hunting' );

	i = Rand( HuntSoundCount );

	if( Hunting[ i ] != None )
	{
		aGrunt.PlaySound( Hunting[ i ], SLOT_Talk, HumanNPC(aGrunt).GetSpeechVolume(), true,aGrunt.SoundRadius, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = Hunting[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastHuntingSound = Hunting[ i ];
	}
}

function PlaySeeTeamDeathSound( Pawn aGrunt )
{
	local int i;
	local int SeeTeamDeathCount;

	SeeTeamDeathCount = GetSoundCount( 'SeeTeamDeath' );

	i = Rand( SeeTeamDeathCount );

	if( SeeTeamDeath[ i ] != None )
	{
		aGrunt.PlaySound( SeeTeamDeath[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,aGrunt.SoundRadius, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = SeeTeamDeath[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastSeeTeamDeathSound = SeeTeamDeath[ i ];
	}
}

function PlayAcquisitionSound( Pawn aGrunt )
{
	local int i;
	local int AcquisitionCount;

	AcquisitionCount = GetSoundCount( 'Acquisition' );

	i = Rand( AcquisitionCount );

	if( Acquisition[ i ] != None )
	{
		aGrunt.PlaySound( Acquisition[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = Acquisition[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastAcquisitionSound = Acquisition[ i ];
	}
}

function PlayCoverReachedSound( Pawn aGrunt )
{
	local int i;
	local int CoverReachedCount;

	CoverReachedCount = GetSoundCount( 'CoverReached' );

	i = Rand( CoverReachedCount );

	if( CoverReached[ i ] != None )
	{
		aGrunt.PlaySound( CoverReached[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = CoverReached[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastCoverReachedSound = CoverReached[ i ];
	}
}

function PlayCoverPointSound( Pawn aGrunt )
{
	local int i;
	local int CoverPointCount;

	CoverPointCount = GetSoundCount( 'CoverPoint' );

	i = Rand( CoverPointCount );

	if( CoverPoint[ i ] != None )
	{
		aGrunt.PlaySound( CoverPoint[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = CoverPoint[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastCoverPointSound = CoverPoint[ i ];
	}
}	

function PlayPainSound( Pawn aGrunt )
{
	local int i;
	local int PainCount;

	PainCount = GetSoundCount( 'Pain' );

	i = Rand( PainCount );

	if( Pain[ i ] != None )
	{
		aGrunt.PlaySound( Pain[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = Pain[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastPainSound = Pain[ i ];
	}
}

function PlayRangedAttackSound( Pawn aGrunt )
{
	local int i;
	local int RangedAttackCount;

	RangedAttackCount = GetSoundCount( 'RangedAttack' );
	
	//log( "RangedAttackCount: "$RangedAttackCount );

	i = Rand( RangedAttackCount );

	//log( "i: "$i );

	//log( "Sound to play is "$RangedAttack[ i ] );

	if( RangedAttack[ i ] != None )
	{
		aGrunt.PlaySound( RangedAttack[ i ], SLOT_TALK, HumanNPC(aGrunt).GetSpeechVolume(), true,, GruntList[ GetGruntIndex( aGrunt ) ].VoicePitch, true );
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundPlayed = RangedAttack[ i ];
		GruntList[ GetGruntIndex( aGrunt ) ].LastSoundTime = Level.TimeSeconds;
		LastRangedAttackSound = RangedAttack[ i ];
	}
}

auto state SettingUp
{
	function BeginState()
	{
		SetTimer( 0.2, false );
	}

	function Timer( optional int TimerNum )
	{
		local HumanNPC Grunt;
		
		foreach allactors( class'HumanNPC', Grunt )
		{
			//log( "--- "$self$" adding grunt "$Grunt$" to list." );
			if(Grunt.myVoiceType==VoiceSwat)
			AddGrunt( Grunt );
		}
	}
}

DefaultProperties
{
	Acquisition(0)=Sound'a_edf.Acquisition.EDF_ISeeHim'
	Acquisition(1)=Sound'a_edf.Acquisition.EDF_TargetAcquired'
	Acquisition(2)=Sound'a_edf.Acquisition.EDF_OpenFire'
	Acquisition(3)=Sound'a_edf.Acquisition.EDF_EngagingEnemy'
	Acquisition(4)=Sound'a_edf.Idling.EDF_YouHearSomething'

	Idling(0)=Sound'a_edf.Idling.EDF_LockAndLoadPeople'
	Idling(1)=Sound'a_edf.Idling.EDF_AreaSecure'
	Idling(2)=Sound'a_edf.Idling.EDF_YouHearSomething'
	Idling(3)=Sound'a_edf.Idling.EDF_StayFrosty'
	Idling(4)=Sound'a_edf.Idling.EDF_SectorSecure'

	RangedAttack(0)=Sound'a_edf.RangedAttack.EDF_HesMine'
	RangedAttack(1)=Sound'a_edf.RangedAttack.EDF_ShortControlledBursts'
	RangedAttack(2)=Sound'a_edf.RangedAttack.EDF_LayDownSupressingFire'
	RangedAttack(3)=Sound'a_edf.RangedAttack.EDF_PinHimDown'
	RangedAttack(4)=Sound'a_edf.RangedAttack.EDF_SprayTheArea'
	RangedAttack(5)=Sound'a_edf.RangedAttack.EDF_CheckThatCrossFire'
	RangedAttack(6)=Sound'a_edf.RangedAttack.EDF_ReturnFire'

	Hunting(0)=Sound'a_edf.Hunting.EDF_ImGoingIn'
	Hunting(1)=Sound'a_edf.Hunting.EDF_MoveUpMoveUp'
	Hunting(2)=Sound'a_edf.Hunting.EDF_CoverMe'
	Hunting(3)=Sound'a_edf.Hunting.EDF_RequestingCoverFire'

	Death(0)=Sound'a_edf.Pain.EDF_Scream03'
	Death(1)=Sound'a_edf.Pain.EDF_Scream04'

	Pain(0)=Sound'a_edf.Pain.EDF_UnderAttack'
	Pain(1)=Sound'a_edf.Pain.EDF_ImHit'
	Pain(2)=Sound'a_edf.Pain.EDF_TakingHostileFire'

	SeeTeamDeath(0)=Sound'a_edf.SeeTeamDeath.EDF_Casualties'
	SeeTeamDeath(1)=Sound'a_edf.SeeTeamDeath.EDF_ManDown'
	SeeTeamDeath(2)=Sound'a_edf.SeeTeamDeath.EDF_WeNeedBackup'
	SeeTeamDeath(3)=Sound'a_edf.SeeTeamDeath.EDF_Medic'
	SeeTeamDeath(4)=Sound'a_edf.SeeTeamDeath.EDF_SendBackup'

	CoverPoint(0)=Sound'a_edf.CoverPoint.EDF_DiggingIn'
	CoverPoint(1)=Sound'a_edf.CoverPoint.EDF_HoldPosition'
	CoverPoint(2)=Sound'a_edf.CoverPoint.EDF_HeadingForCover'
	CoverPoint(3)=Sound'a_edf.CoverPoint.EDF_TakeCover'
	CoverPoint(4)=Sound'a_edf.CoverPoint.EDF_FallBackFallBack'

	CoverReached(0)=Sound'a_edf.CoverPoint.EDF_DiggingIn'
	CoverReached(1)=Sound'a_edf.CoverPoint.EDF_HoldPosition'
	CoverReached(2)=Sound'a_edf.CoverPoint.EDF_ImClear'

	KilledDuke(0)=Sound'a_edf.KilledDuke.EDF_TargetNeutralized'
	KilledDuke(1)=Sound'a_edf.KilledDuke.EDF_AreaSecure'

	PinDownFire(0)=Sound'a_edf.PinDownFire.EDF_SprayTheArea'
	PinDownFire(1)=Sound'a_edf.PinDownFire.EDF_PinHimDown'
	PinDownFire(2)=Sound'a_edf.PinDownFire.EDF_LayDownSupressingFire'
}
