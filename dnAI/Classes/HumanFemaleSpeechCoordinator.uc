//=============================================================================
// HumanFemaleSpeechCoordinator   Created by _w4s9 Updated by Krispy
// Changelog;
//      9/25/2022 - File Created
//      9/26/2022 - Remove Non Female sounds / Civilian Sounds
//=============================================================================
class HumanFemaleSpeechCoordinator extends EDFSpeechCoordinator;

#exec OBJ LOAD FILE=..\sounds\a_npcvoice.dfx  PACKAGE=Female
#exec OBJ LOAD FILE=..\sounds\a_ambient.dfx  PACKAGE=Screams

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
			if(Grunt.myVoiceType==VoiceHumanFemale)
			AddGrunt( Grunt );
		}
	}
}

DefaultProperties
{
     Acquisition(0)=None
     Acquisition(1)=None
     Acquisition(2)=None
     Acquisition(3)=None
     Acquisition(4)=None
     Hunting(0)=None
     Hunting(1)=None
     Hunting(2)=None
     Hunting(3)=None
     Idling(0)=None
     Idling(1)=None
     Idling(2)=None
     Idling(3)=None
     Pain(0)=Sound'a_npcvoice.Female.linjur1fem'
     Pain(1)=Sound'a_npcvoice.Female.linjur2fem'
     Pain(2)=Sound'a_npcvoice.Female.linjur3fem'
     PinDownFire(0)=None
     PinDownFire(1)=None
     RangedAttack(0)=None
     RangedAttack(1)=None
     RangedAttack(3)=None
     RangedAttack(4)=None
     RangedAttack(5)=None
     SeeTeamDeath(0)=None
     SeeTeamDeath(1)=None
     SeeTeamDeath(2)=None
     SeeTeamDeath(3)=None
     SeeTeamDeath(4)=None
     CoverPoint(0)=None
     CoverPoint(1)=None
     CoverPoint(2)=None
     CoverReached(0)=None
     CoverReached(1)=None
     CoverReached(2)=None
     Death(0)=Sound'a_npcvoice.Female.female01_deathsound1'
     Death(1)=Sound'a_npcvoice.Female.female01_deathsound2'
     Death(2)=Sound'a_npcvoice.Female.female01_deathsound3'
     Panic(0)=Sound'a_ambient.Screams.FScream12'
     Panic(1)=Sound'a_ambient.Screams.FScream13'
     SeeEnemy(0)=Sound'a_npcvoice.Female.female01_deathsound3'
}
