//=============================================================================
// AlienSpeechCoordinator   Created by _w4s9 Updated by Krispy
// Changelog;
//      9/25/2022 - File Created
//      9/26/2022 - Remove Non Lizard Sounds
//=============================================================================
class AlienSpeechCoordinator extends EDFSpeechCoordinator;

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
			if(Grunt.myVoiceType==VoiceAlien)
			AddGrunt( Grunt );
		}
	}
}

DefaultProperties
{
	Acquisition(0)=Sound'D3DSounds.Creatures.LizIntro01'
	Acquisition(1)=Sound'D3DSounds.Creatures.LizIntro02'
	Acquisition(2)=None
	Acquisition(3)=None
	Acquisition(4)=None

	Hunting(0)=None
	Hunting(1)=None
	Hunting(2)=None
	Hunting(3)=None

	Idling(0)=Sound'D3DSounds.Creatures.LizIntro01'
	Idling(1)=Sound'D3DSounds.Creatures.LizIntro02'
	Idling(2)=None
	Idling(3)=None

	Pain(0)=None
	Pain(1)=None
	Pain(2)=None
	Pain(3)=None
	Pain(4)=None

	PinDownFire(0)=None
	PinDownFire(1)=None

	RangedAttack(0)=None
	RangedAttack(1)=None
	RangedAttack(2)=None
	RangedAttack(3)=None
	RangedAttack(4)=None
	RangedAttack(5)=None

	Retreating(0)=None

	SeeTeamDeath(0)=None
	SeeTeamDeath(1)=None
	SeeTeamDeath(2)=None
	SeeTeamDeath(3)=None
	SeeTeamDeath(4)=None
	
	Death(0)=Sound'D3DSounds.Creatures.LizDie01'
	Death(1)=Sound'D3DSounds.Creatures.LizDie02'
	Death(2)=None
	Death(3)=None

	CoverPoint(0)=None
	CoverPoint(1)=None
	CoverPoint(2)=None

	CoverReached(0)=None
	CoverReached(1)=None
	CoverReached(2)=None
}
