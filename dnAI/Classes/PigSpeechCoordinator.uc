//=============================================================================
// PigSpeechCoordinator   Created by _w4s9 Updated by Krispy
// Changelog;
//      9/25/2022 - File Created
//      9/26/2022 - Remove Non Pig Sounds
//=============================================================================
class PigSpeechCoordinator extends EDFSpeechCoordinator;

#exec OBJ LOAD FILE=..\sounds\a_creatures.dfx PACKAGE=PigCop
#exec OBJ LOAD FILE=..\sounds\D3DSounds.dfx PACKAGE=Creatures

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
			if(Grunt.myVoiceType==VoicePig)
			AddGrunt( Grunt );
		}
	}
}

DefaultProperties
{
	Acquisition(0)=Sound'a_creatures.PigCop.E3PigSnort01'
	Acquisition(1)=Sound'a_creatures.PigCop.E3PigSnort02'
	Acquisition(2)=Sound'D3DSounds.Creatures.PigIntro01'
	Acquisition(3)=None
	Acquisition(4)=None

	Hunting(0)=Sound'a_creatures.PigCop.E3PigSnort02'
	Hunting(1)=Sound'a_creatures.PigCop.E3PigSnort03'
	Hunting(2)=None
	Hunting(3)=None

	Idling(0)=Sound'a_creatures.PigCop.PigCop18'
	Idling(1)=Sound'a_creatures.PigCop.PigCop28'
	Idling(2)=Sound'a_creatures.PigCop.PigCop30'
	Idling(3)=Sound'a_creatures.PigCop.PigCop37'

	Pain(0)=Sound'a_creatures.PigCop.E3PigGrowl01'
	Pain(1)=None
	Pain(2)=None
	Pain(3)=None
	Pain(4)=None

	PinDownFire(0)=Sound'a_creatures.PigCop.E3PigSnort03'
	PinDownFire(1)=None

	RangedAttack(0)=Sound'a_creatures.PigCop.E3PigSnort01'
	RangedAttack(1)=Sound'a_creatures.PigCop.E3PigSnort02'
	RangedAttack(2)=None
	RangedAttack(3)=None
	RangedAttack(4)=None
	RangedAttack(5)=None

	Retreating(0)=Sound'a_creatures.PigCop.E3PigRoar01'

	SeeTeamDeath(0)=Sound'D3DSounds.Creatures.PigRoam01'
	SeeTeamDeath(1)=Sound'D3DSounds.Creatures.PigRoam02'
	SeeTeamDeath(2)=None
	SeeTeamDeath(3)=None
	SeeTeamDeath(4)=None

	CoverPoint(0)=Sound'a_creatures.PigCop.E3PigGrowl01'
	CoverPoint(1)=None
	CoverPoint(2)=None

	CoverReached(0)=None
	CoverReached(1)=None
	CoverReached(2)=None
	
	Death(0)=Sound'D3DSounds.Creatures.PigDie01'
	Death(1)=Sound'D3DSounds.Creatures.PigDie02'
}
