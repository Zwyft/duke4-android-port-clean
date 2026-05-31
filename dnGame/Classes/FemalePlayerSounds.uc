//=============================================================================
// FemalePlayerSounds
// Edited by: Krispy
// Edited on: 3/11/2023
//
// Changelog:
//	   12/25/2022 - Restructure Voicepacks
//	   3/11/2023  - Added TriggerVoice for scriptable Duke voicelines
//=============================================================================
class FemalePlayerSounds extends dnVoicePack;

#exec OBJ LOAD FILE=..\Sounds\a_dukevoice.dfx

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

	numTaunts=22

	TauntSound(0)=sound'a_dukevoice.DukeLines.DBleeder'
	TauntSound(1)=sound'a_dukevoice.DukeLines.DBullseye'
	TauntSound(2)=sound'a_dukevoice.DukeLines.DForTheLord'
	TauntSound(3)=sound'a_dukevoice.DukeLines.DGetStarted'
	TauntSound(4)=sound'a_dukevoice.DukeLines.DGutsLook'
	TauntSound(5)=sound'a_dukevoice.DukeLines.DHastaAHole'
	TauntSound(6)=sound'a_dukevoice.DukeLines.DHastaBaby'
	TauntSound(7)=sound'a_dukevoice.DukeLines.DHavingABlast'
	TauntSound(8)=sound'a_dukevoice.DukeLines.DLadyLuck'
	TauntSound(9)=sound'a_dukevoice.DukeLines.DLetsDance'
	TauntSound(10)=sound'a_dukevoice.DukeLines.DLookGood'
	TauntSound(11)=sound'a_dukevoice.DukeLines.DMoreWhere'
	TauntSound(12)=sound'a_dukevoice.DukeLines.DMyKungFu'
	TauntSound(13)=sound'a_dukevoice.DukeLines.DOpenACan'
	TauntSound(14)=sound'a_dukevoice.DukeLines.DPopACap'
	TauntSound(15)=sound'a_dukevoice.DukeLines.DRatBastard'
	TauntSound(16)=sound'a_dukevoice.DukeLines.DYouDieNow'
	TauntSound(17)=sound'a_dukevoice.DukeLines.DSeenNothin'
	TauntSound(18)=sound'a_dukevoice.DukeLines.DStepRightUp'
	TauntSound(19)=sound'a_dukevoice.DukeLines.DThatABitch'
	TauntSound(20)=sound'a_dukevoice.DukeLines.DTimeToDial'
	TauntSound(21)=sound'a_dukevoice.DukeLines.DWhosNext'

	TauntString(0)="What are you, a bleeder?!"
	TauntString(1)="Bullseye!"
	TauntString(2)="I kick ass for the Lord!"
	TauntString(3)="I'm just gettin started!"
	TauntString(4)="You got a lot of guts.  Let's see what they look like."
	TauntAbbrev(4)="You got a lot of guts."
	TauntString(5)="Hasta La Vista...Asshole!"
	TauntString(6)="Hasta La Vista...Baby!"
	TauntString(7)="I'm havin a blast!"
	TauntString(8)="Looks like Lady Luck just gave you the finger!"
	TauntString(9)="Let's Dance!"
	TauntString(10)="Damn, I make this look good!"
	TauntString(11)="Oh yeah?  There's more where that came from!"
	TauntAbbrev(11)="There's more where that came from!"
	TauntString(12)="My kung fu's the best!"
	TauntString(13)="Time to open a can of WhoopAss!"
	TauntString(14)="I'll pop a cap in your ass!"
	TauntString(15)="Die, you rat bastard!"
	TauntString(16)="You Die Now!"
	TauntString(17)="You ain't seen nothin yet!"
	TauntString(18)="Step right up and get some!"
	TauntString(19)="Ain't that a bitch?!"
	TauntString(20)="Time to dial 911!"
	TauntString(21)="Who's Next?!"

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

    LandGrunt=sound'a_dukevoice.Pain.DukePain10'
	UnderWaterPain=sound'a_generic.water.uwdrown1'

    MirrorSounds(0)=sound'a_dukevoice.mirror.DukeMirror1'
    MirrorSounds(1)=sound'a_dukevoice.mirror.DukeMirror2'
    MirrorSounds(2)=sound'a_dukevoice.mirror.DukeMirror3'
    MirrorSounds(3)=sound'a_dukevoice.mirror.DukeMirror4'
    MirrorSounds(4)=sound'a_dukevoice.mirror.DukeMirror5'
	MirrorSounds(5)=sound'a_dukevoice.mirror.DukeMirror6'
    MirrorSounds(6)=sound'a_dukevoice.mirror.DukeMirror7'
    MirrorSounds(7)=sound'a_dukevoice.mirror.DukeMirror8'
    MirrorSounds(8)=sound'a_dukevoice.mirror.DukeMirror9'
    MirrorSounds(9)=sound'a_dukevoice.mirror.DukeMirror10'
	MirrorSounds(10)=sound'a_dukevoice.mirror.DukeMirror11'
    MirrorSounds(11)=sound'a_dukevoice.mirror.DukeMirror12'
	MirrorSounds(12)=sound'a_dukevoice.mirror.DukeMirror13'
	numMirrorSounds=13;

    PickupSounds(0)=sound'a_dukevoice.DukeLines.DGroovy'
    PickupSounds(1)=sound'a_dukevoice.DukeLines.DBuyDollar'
    PickupSounds(2)=sound'a_dukevoice.DukeLines.DFreshHard'
    PickupSounds(3)=sound'a_dukevoice.DukeLines.DCool'
	numPickupSounds=4;

	DeathSounds(0)=sound'a_dukevoice.Pain.DukePainDeath1'
	DeathSounds(1)=sound'a_dukevoice.Pain.DukePainDeath2'
	numDeathSounds=2;

	KillSounds(0)=sound'a_dukevoice.DukeLines.DAllTooEasy'
	KillSounds(1)=sound'a_dukevoice.DukeLines.DAlwaysBetOnDuke'
	KillSounds(2)=sound'a_dukevoice.DukeLines.DAmazeMyself'
	KillSounds(3)=sound'a_dukevoice.DukeLines.DAssKicker'
	KillSounds(4)=sound'a_dukevoice.DukeLines.DBadAss'
	KillSounds(5)=sound'a_dukevoice.DukeLines.DBallsOfSteel'
	KillSounds(6)=sound'a_dukevoice.DukeLines.DBiggestBitchOnThePlanet'
	KillSounds(7)=sound'a_dukevoice.DukeLines.DBirthControl'
	KillSounds(8)=sound'a_dukevoice.DukeLines.DBleeder'
	KillSounds(9)=sound'a_dukevoice.DukeLines.DBreakYourConcentration'
	KillSounds(10)=sound'a_dukevoice.DukeLines.DBullseye'
	KillSounds(11)=sound'a_dukevoice.DukeLines.DBuzzOff'
	KillSounds(12)=sound'a_dukevoice.DukeLines.DComeGetSome'
	KillSounds(13)=sound'a_dukevoice.DukeLines.DConfuciusSayDie'
	KillSounds(14)=sound'a_dukevoice.DukeLines.DDamnYoureUgly'
	KillSounds(15)=sound'a_dukevoice.DukeLines.DDeadAndUgly'
	KillSounds(16)=sound'a_dukevoice.DukeLines.DDidIDoThat'
	KillSounds(17)=sound'a_dukevoice.DukeLines.DDidIHurtYou'
	KillSounds(18)=sound'a_dukevoice.DukeLines.DDieSonOfABitch'
	KillSounds(19)=sound'a_dukevoice.DukeLines.DDukesHere'
	KillSounds(20)=sound'a_dukevoice.DukeLines.DDyinAintALiving'
	KillSounds(21)=sound'a_dukevoice.DukeLines.DEatShitAndDie'
	KillSounds(22)=sound'a_dukevoice.DukeLines.DFailureToCommunicate'
	KillSounds(23)=sound'a_dukevoice.DukeLines.DFeelLucky'
	KillSounds(24)=sound'a_dukevoice.DukeLines.DGenghisKhan'
	KillSounds(25)=sound'a_dukevoice.DukeLines.DGetStarted'
	KillSounds(26)=sound'a_dukevoice.DukeLines.DGodBless'
	KillSounds(27)=sound'a_dukevoice.DukeLines.DGoodDayToBetOnDuke'
	KillSounds(28)=sound'a_dukevoice.DukeLines.DGoodDayToDie'
	KillSounds(29)=sound'a_dukevoice.DukeLines.DGroovy'
	KillSounds(30)=sound'a_dukevoice.DukeLines.DGuyWithTheGun'
	KillSounds(31)=sound'a_dukevoice.DukeLines.DHailToTheKingBaby'
	KillSounds(32)=sound'a_dukevoice.DukeLines.DHastaAHole'
	KillSounds(33)=sound'a_dukevoice.DukeLines.DHastaBaby'
	KillSounds(34)=sound'a_dukevoice.DukeLines.DILikeTheWayYouDie'
	KillSounds(35)=sound'a_dukevoice.DukeLines.DILiveYouDie'
	KillSounds(36)=sound'a_dukevoice.DukeLines.DIceSkateUphill'
	KillSounds(37)=sound'a_dukevoice.DukeLines.DIfItBleeds'
	KillSounds(38)=sound'a_dukevoice.DukeLines.DLadyLuck'
	KillSounds(39)=sound'a_dukevoice.DukeLines.DLetsDance'
	KillSounds(40)=sound'a_dukevoice.DukeLines.DLetsRock'
	KillSounds(41)=sound'a_dukevoice.DukeLines.DLittleFriend'
	KillSounds(42)=sound'a_dukevoice.DukeLines.DLookGood'
	KillSounds(43)=sound'a_dukevoice.DukeLines.DMakeYouHisBitch'
	KillSounds(44)=sound'a_dukevoice.DukeLines.DMedieval'
	KillSounds(45)=sound'a_dukevoice.DukeLines.DMessWithTheBest'
	KillSounds(46)=sound'a_dukevoice.DukeLines.DMoreWhere'
	KillSounds(47)=sound'a_dukevoice.DukeLines.DNegligentDischarge'
	KillSounds(48)=sound'a_dukevoice.DukeLines.DNoPrisoners'
	KillSounds(49)=sound'a_dukevoice.DukeLines.DOopsIDidItAgain'
	KillSounds(50)=sound'a_dukevoice.DukeLines.DOpenACan'
	KillSounds(51)=sound'a_dukevoice.DukeLines.DPieceofMe'
	KillSounds(52)=sound'a_dukevoice.DukeLines.DPopACap'
	KillSounds(53)=sound'a_dukevoice.DukeLines.DRatBastard'
	KillSounds(54)=sound'a_dukevoice.DukeLines.DReadMyBook'
	KillSounds(55)=sound'a_dukevoice.DukeLines.DRockTheWorld'
	KillSounds(56)=sound'a_dukevoice.DukeLines.DSecondAmendmentRights'
	KillSounds(57)=sound'a_dukevoice.DukeLines.DSeeYouInHell'
	KillSounds(58)=sound'a_dukevoice.DukeLines.DSeenNothin'
	KillSounds(59)=sound'a_dukevoice.DukeLines.DShouldntHaveFuckedWith'
	KillSounds(60)=sound'a_dukevoice.DukeLines.DSmackDabOnYourAss'
	KillSounds(61)=sound'a_dukevoice.DukeLines.DStepRightUp'
	KillSounds(62)=sound'a_dukevoice.DukeLines.DStopWastingAir'
	KillSounds(63)=sound'a_dukevoice.DukeLines.DThatABitch'
	KillSounds(64)=sound'a_dukevoice.DukeLines.DThatsGonnaLeaveAMark'
	KillSounds(65)=sound'a_dukevoice.DukeLines.DThemApples'
	KillSounds(66)=sound'a_dukevoice.DukeLines.DThinkAgain'
	KillSounds(67)=sound'a_dukevoice.DukeLines.DTimeFlies'
	KillSounds(68)=sound'a_dukevoice.DukeLines.DTimeToDie'
	KillSounds(69)=sound'a_dukevoice.DukeLines.DTimeToSleep'
	KillSounds(70)=sound'a_dukevoice.DukeLines.DWhatAPussy'
	KillSounds(71)=sound'a_dukevoice.DukeLines.DWhatAShame'
	KillSounds(72)=sound'a_dukevoice.DukeLines.DWhoWantsSome'
	KillSounds(73)=sound'a_dukevoice.DukeLines.DWhoopAss'
	KillSounds(74)=sound'a_dukevoice.DukeLines.DWhosNext'
	KillSounds(75)=sound'a_dukevoice.DukeLines.DYouDieNow'
	KillSounds(76)=sound'a_dukevoice.DukeLines.DYouGuysSuck'
	KillSounds(77)=sound'a_dukevoice.DukeLines.DYourFaceYourAss'
	KillSounds(78)=sound'a_dukevoice.DukeLines.DYoureADisease'
	KillSounds(79)=sound'a_dukevoice.DukeLines.DYoureFucked'
    NumKillSounds=80;

	KungFuKillSounds(0)=sound'a_dukevoice.DukeLines.DMyKungFu'
	KungFuKillSounds(1)=sound'a_dukevoice.DukeLines.DBloodOnBoots'
	KungFuKillSounds(2)=sound'a_dukevoice.DukeLines.DGivingTheBoot'
	NumKungFuKillSounds=3;

	MessyKillSounds(0)=sound'a_dukevoice.DukeLines.DCloseEncounter'
	MessyKillSounds(1)=sound'a_dukevoice.DukeLines.DGutsLook'
	MessyKillSounds(2)=sound'a_dukevoice.DukeLines.DHavingABlast'
	MessyKillSounds(3)=sound'a_dukevoice.DukeLines.DTimeToDial'
	MessyKillSounds(4)=sound'a_dukevoice.DukeLines.DYippie'
	MessyKillSounds(5)=sound'a_dukevoice.DukeLines.DCleanupOnAisleFour'
	MessyKillSounds(6)=sound'a_dukevoice.DukeLines.DDisgusting'
	MessyKillSounds(7)=sound'a_dukevoice.DukeLines.DErased'
	MessyKillSounds(8)=sound'a_dukevoice.DukeLines.DRedRingOfDeath'
	MessyKillSounds(9)=sound'a_dukevoice.DukeLines.DRottenWayToDie'
	MessyKillSounds(10)=sound'a_dukevoice.DukeLines.DBlowItAss'
	MessyKillSounds(11)=sound'a_dukevoice.DukeLines.DBlowThisParty'
	MessyKillSounds(12)=sound'a_dukevoice.DukeLines.DGetThatOuttaHere'
	MessyKillSounds(13)=sound'a_dukevoice.DukeLines.DSurveySaysYoureDead'
	NumMessyKillSounds=14;

	EndPissSounds(0)=sound'a_dukevoice.DukeLines.DMuchBetter'
	EndPissSounds(1)=sound'a_dukevoice.DukeLines.DMuchBetter' // Added again to increase probability
	EndPissSounds(2)=sound'a_dukevoice.DukeLines.DBallsLighter'
	NumEndPissSounds=3;

	MegaHeal=sound'a_dukevoice.DukeLines.DMuchBetter'
	Heal=sound'a_dukevoice.DukeLines.DAhhh'

	Falling_MajorPainSounds(0)=sound'a_dukevoice.Pain.DukePainMajor1'
	Falling_MajorPainSounds(1)=sound'a_dukevoice.Pain.DukePainMajor2'
	Falling_MajorPainSounds(2)=sound'a_dukevoice.Pain.DukePainMajor3'
	Falling_MajorPainSounds(3)=sound'a_dukevoice.Pain.DukePainMajor4'
	NumFallingMajorPainSounds=4;

	Falling_PainSounds(0)=sound'a_dukevoice.Pain.DukePain10'
	Falling_PainSounds(1)=sound'a_dukevoice.Pain.DukePain11'
	Falling_PainSounds(2)=sound'a_dukevoice.Pain.DukePain12'
	NumFallingPainSounds=3;

	PainSounds(0)=sound'a_dukevoice.Pain.DukePain1'
	PainSounds(1)=sound'a_dukevoice.Pain.DukePain2'
	PainSounds(2)=sound'a_dukevoice.Pain.DukePain3'
	PainSounds(3)=sound'a_dukevoice.Pain.DukePain4'
	PainSounds(4)=sound'a_dukevoice.Pain.DukePain5'
	PainSounds(5)=sound'a_dukevoice.Pain.DukePain6'
	PainSounds(6)=sound'a_dukevoice.Pain.DukePain7'
	PainSounds(7)=sound'a_dukevoice.Pain.DukePain8'
	PainSounds(8)=sound'a_dukevoice.Pain.DukePain9'
	PainSounds(9)=sound'a_dukevoice.Pain.DukePain10'
	PainSounds(10)=sound'a_dukevoice.Pain.DukePain11'
	PainSounds(11)=sound'a_dukevoice.Pain.DukePain12'
	PainSounds(12)=sound'a_dukevoice.Pain.DukePain13'
	PainSounds(13)=sound'a_dukevoice.Pain.DukePain14'
	PainSounds(14)=sound'a_dukevoice.Pain.DukePain15'
	PainSounds(15)=sound'a_dukevoice.Pain.DukePain16'
	PainSounds(16)=sound'a_dukevoice.Pain.DukePain17'
	NumPainSounds=17;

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
