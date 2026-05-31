//=============================================================================
// PigcopPlayerSounds
// Edited by: Krispy
// Edited on: 3/11/2023
//
// Changelog:
//	   12/25/2022 - Restructure Voicepacks
//	   3/11/2023  - Added TriggerVoice for scriptable Duke voicelines
//=============================================================================
class PigcopPlayerSounds extends dnVoicePack;

#exec OBJ LOAD FILE=..\sounds\a_creatures.dfx
#exec OBJ LOAD FILE=..\sounds\D3DSounds.dfx

DefaultProperties
{
	TestSound=Sound'D3DSounds.Creatures.PigIntro01'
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

	numTaunts=3

    TauntSound(0)=Sound'a_creatures.PigCop.E3PigSnort01'
    TauntSound(1)=Sound'a_creatures.PigCop.E3PigSnort02'
    TauntSound(2)=Sound'a_creatures.PigCop.E3PigSnort03'

	TauntString(0)="*Pig Snort Sounds*!!!"
	TauntString(1)="*Pig Snort Sounds*?"
	TauntString(2)="*Pig Snort Sounds*"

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

    LandGrunt=Sound'a_creatures.PigCop.E3PigSnort01'
	UnderWaterPain=Sound'a_generic.water.uwdrown1'

    MirrorSounds(0)=Sound'D3DSounds.Creatures.PigRoam01'
    MirrorSounds(1)=Sound'D3DSounds.Creatures.PigRoam02'
	numMirrorSounds=2;

    PickupSounds(0)=Sound'a_creatures.PigCop.E3PigSnort01'
    PickupSounds(1)=Sound'a_creatures.PigCop.E3PigSnort02'
	numPickupSounds=2;

	DeathSounds(0)=Sound'D3DSounds.Creatures.PigDie01'
	DeathSounds(1)=Sound'D3DSounds.Creatures.PigDie02'
	numDeathSounds=2;

    KillSounds(0)=Sound'a_creatures.PigCop.E3PigSnort01'
    KillSounds(1)=Sound'a_creatures.PigCop.E3PigSnort02'
    KillSounds(2)=Sound'a_creatures.PigCop.E3PigSnort03'
    NumKillSounds=3;

    KungFuKillSounds(0)=Sound'a_creatures.PigCop.PigCop18'
    KungFuKillSounds(1)=Sound'a_creatures.PigCop.PigCop28'
    KungFuKillSounds(2)=Sound'a_creatures.PigCop.PigCop30'
    //KungFuKillSounds(3)=Sound'a_creatures.PigCop.PigCop37'
	NumKungFuKillSounds=3;

    MessyKillSounds(0)=Sound'a_creatures.PigCop.E3PigSnort01'
    MessyKillSounds(1)=Sound'a_creatures.PigCop.E3PigSnort02'
    MessyKillSounds(2)=Sound'a_creatures.PigCop.E3PigSnort03'
	NumMessyKillSounds=3;

	MegaHeal=None
	Heal=None

    EndPissSounds(0)=Sound'a_creatures.PigCop.PigCop18'
    EndPissSounds(1)=Sound'a_creatures.PigCop.PigCop28'
    EndPissSounds(2)=Sound'a_creatures.PigCop.PigCop30'
    //EndPissSounds(3)=Sound'a_creatures.PigCop.PigCop37'
	NumEndPissSounds=3;

	Falling_MajorPainSounds(0)=Sound'a_creatures.PigCop.E3PigGrowl01'
	Falling_MajorPainSounds(1)=Sound'a_creatures.PigCop.E3PigGrowl01'
	NumFallingMajorPainSounds=2;

	Falling_PainSounds(0)=Sound'a_creatures.PigCop.E3PigGrowl01'
	Falling_PainSounds(1)=Sound'a_creatures.PigCop.E3PigGrowl01'
	NumFallingPainSounds=2;

	PainSounds(0)=Sound'a_creatures.PigCop.E3PigGrowl01'
	PainSounds(1)=Sound'a_creatures.PigCop.E3PigGrowl01'
	NumPainSounds=2;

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