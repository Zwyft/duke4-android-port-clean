//=============================================================================
// SnatchedSpeechCoordinator   Created by _w4s9 Updated by Krispy
// Changelog;
//      9/25/2022 - File Created
//      9/26/2022 - Remove Non Snatched sounds
//=============================================================================
class SnatchedSpeechCoordinator extends EDFSpeechCoordinator;

#exec OBJ LOAD FILE=..\sounds\a_npcvoice.dfx PACKAGE=Snatched

auto state SettingUp
{
	function BeginState()
	{
		local HumanNPC Grunt;
		
		foreach allactors( class'HumanNPC', Grunt )
		{
			//log( "--- "$self$" adding grunt "$Grunt$" to list." );
			if(Grunt.myVoiceType==VoiceSnatched)
			AddGrunt( Grunt );
		}
	}

}

DefaultProperties
{
	Acquisition(0)=Sound'a_npcvoice.Snatched.chlng2mr'
	Acquisition(1)=Sound'a_npcvoice.Snatched.chlng3mr'
	Acquisition(2)=None
	Acquisition(3)=None
	Acquisition(4)=None

	Hunting(0)=Sound'a_npcvoice.Snatched.threat1WL'
	Hunting(1)=None
	Hunting(2)=None
	Hunting(3)=None

	Idling(0)=Sound'a_npcvoice.Snatched.roam1WL'
	Idling(1)=None
	Idling(2)=None
	Idling(3)=None

	Pain(0)=Sound'a_npcvoice.Snatched.injur1t'
	Pain(1)=Sound'a_npcvoice.Snatched.injur2t'
	Pain(2)=Sound'a_npcvoice.Snatched.injur2mr'
	Pain(3)=Sound'a_npcvoice.Snatched.injur3mr'

	PinDownFire(0)=None
	PinDownFire(1)=None

	RangedAttack(0)=None
	RangedAttack(1)=None
	RangedAttack(2)=None
	RangedAttack(3)=None
	RangedAttack(4)=None
	RangedAttack(5)=None

	Retreating(0)=None

	SeeTeamDeath(0)=Sound'a_npcvoice.Snatched.nearbymr'
	SeeTeamDeath(1)=Sound'a_npcvoice.Snatched.threat1WL'
	SeeTeamDeath(2)=None
	SeeTeamDeath(3)=None
	SeeTeamDeath(4)=None

	CoverPoint(0)=None
	CoverPoint(1)=None
	CoverPoint(2)=None

	CoverReached(0)=None
	CoverReached(1)=None
	CoverReached(2)=None

	Death(0)=Sound'a_npcvoice.Snatched.death1sk'
	Death(1)=Sound'a_npcvoice.Snatched.death2sk'
	Death(2)=Sound'a_npcvoice.Snatched.DeathCry1WL'
}
