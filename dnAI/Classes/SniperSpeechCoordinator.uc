//=============================================================================
// SniperSpeechCoordinator   Created by _w4s9 Updated by Krispy
// Changelog;
//      9/25/2022 - File Created
//      9/26/2022 - Remove Non Sniper sounds
//=============================================================================
class SniperSpeechCoordinator extends EDFSpeechCoordinator;

#exec OBJ LOAD FILE=..\sounds\a_npcvoice.dfx  PACKAGE=Female
#exec OBJ LOAD FILE=..\sounds\a_edf.dfx PACKAGE=Sniper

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
			if(Grunt.myVoiceType==VoiceSniper)
			AddGrunt( Grunt );
		}
	}
}

DefaultProperties
{
	Acquisition(0)=Sound'a_edf.Sniper.ISeeTheTarget'
	Acquisition(1)=Sound'a_edf.Sniper.PositionCompromised'
	Acquisition(2)=None
	Acquisition(3)=None
	Acquisition(4)=None

	Hunting(0)=Sound'a_edf.Sniper.Scanningthearea'
	Hunting(1)=Sound'a_edf.Sniper.LostTarget'
	Hunting(2)=None
	Hunting(3)=None

	Idling(0)=Sound'a_edf.Sniper.Scanningthearea'
	Idling(1)=Sound'a_edf.Sniper.MaintainingHiGround'
	Idling(2)=None
	Idling(3)=None

	Pain(0)=Sound'a_npcvoice.Female.linjur1fem'
	Pain(1)=Sound'a_npcvoice.Female.linjur2fem'
	Pain(2)=Sound'a_npcvoice.Female.linjur3fem'
	Pain(3)=None

	PinDownFire(0)=None
	PinDownFire(1)=None

	RangedAttack(0)=Sound'a_edf.Sniper.TargetInmysight'
	RangedAttack(1)=Sound'a_edf.Sniper.Takingtheshot'

	RangedAttack(2)=None
	RangedAttack(3)=None
	RangedAttack(4)=None
	RangedAttack(5)=None

	Retreating(0)=Sound'a_edf.Sniper.PositionCompromised'
	SeeTeamDeath(0)=None
	SeeTeamDeath(1)=None
	SeeTeamDeath(2)=None
	SeeTeamDeath(3)=None
	SeeTeamDeath(4)=None

	CoverPoint(0)=Sound'a_edf.Sniper.MaintainingHiGround'

	CoverPoint(1)=None
	CoverPoint(2)=None

	CoverReached(0)=None
	CoverReached(1)=None
	CoverReached(2)=None

	Death(0)=Sound'a_npcvoice.Female.death1dfem'
	Death(1)=Sound'a_npcvoice.Female.death2afem'
	Death(2)=Sound'a_npcvoice.Female.death3cfem'
	Death(3)=Sound'a_npcvoice.Female.death4cfem'
}
