//=============================================================================
// EDFPlayerSounds
// Edited by: Krispy
// Edited on: 3/11/2023
//
// Changelog:
//	   12/25/2022 - Restructure Voicepacks
//	   3/11/2023  - Added TriggerVoice for scriptable Duke voicelines
//=============================================================================
class EDFPlayerSounds extends dnVoicePack;

#exec OBJ LOAD FILE=..\sounds\a_edf.dfx

DefaultProperties
{
	TestSound=sound'a_dukevoice.DukeLines.DForTheLord'
/*
	NameSound(0)=Male1Voice.M1RedLeader
	NameSound(1)=Male1Voice.M1BlueLeader
	NameSound(2)=Male1Voice.M1GreenLeader
	NameSound(3)=Male1Voice.M1GoldLeader
	NameTime(0)=0.96
	NameTime(1)=1.10
	NameTime(2)=1.02
	NameTime(3)=0.99

	numAcks=4

	AckSound(0)=Male1Voice.M1GotIt
	AckSound(1)=Male1Voice.M1Roger
	AckSound(2)=Male1Voice.M1OnMyWay
	AckSound(3)=Male1Voice.M1ImOnIt
	AckTime(0)=0.78
	AckTime(1)=0.81
	AckTime(2)=0.98
	AckTime(3)=0.98
	AckString(0)="Got it"
	AckString(1)="Roger"
	AckString(2)="On my way"
	AckString(3)="I'm on it."

	numFFires=2

	FFireSound(0)=Male1Voice.M1SameTeam
	FFireSound(1)=Male1Voice.M1Idiot
	FFireString(0)="Hey! Same team!"
	FFireString(1)="I'm on your team, you idiot!"
	FFireAbbrev(1)="On your team!"
*/

	numTaunts=5

	TauntSound(0)=Sound'a_edf.Acquisition.EDF_ISeeHim'
	TauntSound(1)=Sound'a_edf.Acquisition.EDF_TargetAcquired'
	TauntSound(2)=Sound'a_edf.Acquisition.EDF_OpenFire'
	TauntSound(3)=Sound'a_edf.Acquisition.EDF_EngagingEnemy'
	TauntSound(4)=Sound'a_edf.Idling.EDF_YouHearSomething'

	TauntString(0)="I See Him!"
	TauntString(1)="Target Acquired."
	TauntString(2)="Open Fire!"
	TauntString(3)="Engaging Enemy!"
	TauntString(4)="You Hear Something?"

/*
	MatureTaunt(2)=1
	MatureTaunt(6)=1

	OrderSound(0)=Male1Voice.M1Defend
	OrderSound(1)=Male1Voice.M1Hold
	OrderSound(2)=Male1Voice.M1Assault
	OrderSound(3)=Male1Voice.M1Coverme
	OrderSound(4)=Male1Voice.M1Engage
	OrderSound(10)=Male1Voice.M1TakeFlag
	OrderSound(11)=Male1Voice.M1searchDestroy
	OrderString(0)="Defend the base."
	OrderAbbrev(0)="Defend"
	OrderString(1)="Hold this position."
	OrderString(2)="Assault the base."
	OrderAbbrev(2)="Attack"
	OrderString(3)="Cover me."
	OrderString(4)="Engage according to operational parameters."
	OrderAbbrev(4)="Freelance."
	OrderString(10)="Take their flag."
	OrderString(11)="Search and destroy."

	OtherSound(0)=Male1Voice.M1uncovered
	OtherSound(1)=Male1Voice.M1getflagback
	OtherSound(2)=Male1Voice.M1IGotFlag
	OtherSound(3)=Male1Voice.M1gotyourback
	OtherSound(4)=Male1Voice.M1ImHit
	OtherSound(5)=Male1Voice.M1ManDown
	OtherSound(6)=Male1Voice.M1UnderAttack
	OtherSound(7)=Male1Voice.M1YouGotPoint
	OtherSound(8)=Male1Voice.M1IGotFlag
	OtherSound(9)=Male1Voice.M1InPosition
	OtherSound(10)=Male1Voice.M1OnMyWay
	OtherSound(11)=Male1Voice.M1PointSecure
	OtherSound(12)=Male1Voice.M1EnemyCarrier
	OtherSound(13)=Male1Voice.M1Backup
	OtherSound(14)=Male1Voice.M1TakeDown
	OtherSound(15)=Male1Voice.M1GotYouCovered
	OtherSound(16)=Male1Voice.M1ObjectDestroy
	OtherString(0)="Base is uncovered!"
	OtherString(1)="Somebody get our flag back!"
	OtherAbbrev(1)="Get our flag!"
	OtherString(2)="I've got the flag."
	OtherAbbrev(2)="Got the flag."
	OtherString(3)="I've got your back."
	OtherAbbrev(3)="Got your back."
	OtherString(4)="I'm hit!"
	OtherString(5)="Man down!"
	OtherString(6)="I'm under heavy attack!"
	OtherAbbrev(6)="Under attack!"
	OtherString(7)="You got point."
	OtherString(8)="I've got our flag."
	OtherAbbrev(8)="Got our flag."
	OtherString(9)="I'm in position."
	OtherAbbrev(9)="In position."
	OtherString(10)="On my way."
	OtherString(11)="Control point is secure."
	OtherAbbrev(11)="Point is secure."
	OtherString(12)="Enemy flag carrier is here."
	OtherAbbrev(12)="Enemy carrier here."
	OtherString(13)="I need some backup."
	OtherString(14)="Take them down."
	OtherString(15)="I've got you covered."
	OtherAbbrev(15)="Got you covered."
	OtherString(16)="Objective destroyed."
*/

    LandGrunt=Sound'a_edf.Pain.EDF_Scream03'
	UnderWaterPain=sound'a_generic.water.uwdrown1'

	MirrorSounds(0)=Sound'a_edf.Idling.EDF_LockAndLoadPeople'
	MirrorSounds(1)=Sound'a_edf.Idling.EDF_AreaSecure'
	MirrorSounds(2)=Sound'a_edf.Idling.EDF_YouHearSomething'
	MirrorSounds(3)=Sound'a_edf.Idling.EDF_StayFrosty'
	MirrorSounds(4)=Sound'a_edf.Idling.EDF_SectorSecure'
	numMirrorSounds=5;

	PickupSounds(0)=Sound'a_edf.CoverPoint.EDF_DiggingIn'
	PickupSounds(1)=Sound'a_edf.CoverPoint.EDF_HoldPosition'
	PickupSounds(2)=Sound'a_edf.CoverPoint.EDF_ImClear'
	numPickupSounds=3;

	DeathSounds(0)=Sound'a_edf.Pain.EDF_Scream03'
	DeathSounds(1)=Sound'a_edf.Pain.EDF_Scream04'
	numDeathSounds=2;

	KillSounds(0)=Sound'a_edf.KilledDuke.EDF_TargetNeutralized'
	KillSounds(1)=Sound'a_edf.KilledDuke.EDF_AreaSecure'
    NumKillSounds=2;

	KungFuKillSounds(0)=Sound'a_edf.Hunting.EDF_ImGoingIn'
	KungFuKillSounds(1)=Sound'a_edf.Hunting.EDF_MoveUpMoveUp'
	KungFuKillSounds(2)=Sound'a_edf.Hunting.EDF_CoverMe'
	//KungFuKillSounds(3)=Sound'a_edf.Hunting.EDF_RequestingCoverFire'
	NumKungFuKillSounds=3;

	MessyKillSounds(0)=Sound'a_edf.Hunting.EDF_ImGoingIn'
	MessyKillSounds(1)=Sound'a_edf.Hunting.EDF_MoveUpMoveUp'
	MessyKillSounds(2)=Sound'a_edf.Hunting.EDF_CoverMe'
	MessyKillSounds(3)=Sound'a_edf.Hunting.EDF_RequestingCoverFire'
	NumMessyKillSounds=4;

	EndPissSounds(0)=Sound'a_edf.KilledDuke.EDF_TargetNeutralized'
	EndPissSounds(1)=Sound'a_edf.KilledDuke.EDF_AreaSecure'
	NumEndPissSounds=2;

	MegaHeal=None
	Heal=None

	Falling_MajorPainSounds(0)=Sound'a_edf.Pain.EDF_UnderAttack'
	Falling_MajorPainSounds(1)=Sound'a_edf.Pain.EDF_ImHit'
	Falling_MajorPainSounds(2)=Sound'a_edf.Pain.EDF_TakingHostileFire'
	NumFallingMajorPainSounds=3;

	Falling_PainSounds(0)=Sound'a_edf.Pain.EDF_UnderAttack'
	Falling_PainSounds(1)=Sound'a_edf.Pain.EDF_ImHit'
	Falling_PainSounds(2)=Sound'a_edf.Pain.EDF_TakingHostileFire'
	NumFallingPainSounds=3;

	PainSounds(0)=Sound'a_edf.Pain.EDF_UnderAttack'
	PainSounds(1)=Sound'a_edf.Pain.EDF_ImHit'
	PainSounds(2)=Sound'a_edf.Pain.EDF_TakingHostileFire'
	NumPainSounds=3;

	// Scripted Voicelines used in maps
	ScriptedVoiceLine(0)=None
	ScriptedVoiceLine(1)=None
	ScriptedVoiceLine(2)=None
	ScriptedVoiceLine(3)=None
	ScriptedVoiceLine(4)=None
	ScriptedVoiceLine(5)=None
	ScriptedVoiceLine(6)=None
	ScriptedVoiceLine(7)=None
	ScriptedVoiceLine(8)=None
	ScriptedVoiceLine(9)=None
	ScriptedVoiceLine(10)=None
	ScriptedVoiceLine(11)=None
	ScriptedVoiceLine(12)=None
	ScriptedVoiceLine(13)=None
	ScriptedVoiceLine(14)=None
	ScriptedVoiceLine(15)=None
	ScriptedVoiceLine(16)=None
	ScriptedVoiceLine(17)=None
	ScriptedVoiceLine(18)=None
	ScriptedVoiceLine(19)=None
	ScriptedVoiceLine(20)=None
	ScriptedVoiceLine(21)=None
	ScriptedVoiceLine(22)=None
	ScriptedVoiceLine(23)=None
	ScriptedVoiceLine(24)=None
	ScriptedVoiceLine(25)=None
	ScriptedVoiceLine(26)=None
	ScriptedVoiceLine(27)=None
	ScriptedVoiceLine(28)=None
	ScriptedVoiceLine(29)=None
	ScriptedVoiceLine(30)=None
	ScriptedVoiceLine(31)=None
	ScriptedVoiceLine(32)=None
	ScriptedVoiceLine(33)=None
	ScriptedVoiceLine(34)=None
	ScriptedVoiceLine(35)=None
	ScriptedVoiceLine(36)=None
	ScriptedVoiceLine(37)=None
	ScriptedVoiceLine(38)=None
	ScriptedVoiceLine(39)=None
	ScriptedVoiceLine(40)=None
	ScriptedVoiceLine(41)=None
	ScriptedVoiceLine(42)=None
	ScriptedVoiceLine(43)=None
	ScriptedVoiceLine(44)=None
	ScriptedVoiceLine(45)=None
	ScriptedVoiceLine(46)=None
	ScriptedVoiceLine(47)=None
	ScriptedVoiceLine(48)=None
	ScriptedVoiceLine(49)=None
	ScriptedVoiceLine(50)=None
	ScriptedVoiceLine(51)=None
	ScriptedVoiceLine(52)=None
	ScriptedVoiceLine(53)=None
	ScriptedVoiceLine(54)=None
	ScriptedVoiceLine(55)=None
	ScriptedVoiceLine(56)=None
	ScriptedVoiceLine(57)=None
	ScriptedVoiceLine(58)=None
	ScriptedVoiceLine(59)=None
	ScriptedVoiceLine(60)=None
	ScriptedVoiceLine(61)=None
	ScriptedVoiceLine(62)=None
	ScriptedVoiceLine(63)=None
}
