//=============================================================================
// TriggerSnatched   Edited by _w4s9
// Changelog;
//      9/25/2022 - File Edited to support the new EDFSpeechCoordinator
//=============================================================================
class TriggerSnatched extends Trigger;

var actor TouchActor;
var() bool bHeadTrackInstigator;

function Touch( actor Other )
{
	local HumanNPC Victim;

	if( Other.IsA( 'PlayerPawn' ) )
	{
		foreach allactors( class'HumanNPC', Victim, Event )
		{
			if( bHeadTrackInstigator )
			{
				Victim.EnableHeadTracking( true );
				Victim.HeadTrackingActor = Other;
			}

			Victim.bVisiblySnatched = true;
			Victim.SpeechCoordinator.RemoveGrunt( Victim );
			Victim.SpeechCoordinator = SnatchedSpeechCoordinator( dnSinglePlayer( Level.Game ).SpeechCoordinatorSnatched );
			Victim.SpeechCoordinator.AddGrunt( Victim );
			Victim.SpeechCoordinator.RequestSound( Victim, 'Pain' );
			Victim.GotoState( 'SnatchedEffects' );
			Victim.bAggressiveToPlayer = true;
		}
	
		TouchActor = Other;

		Disable( 'Touch' );
	}
}

function UnTouch( actor Other )
{
	if( Other == TouchActor )
		Enable( 'Touch' );
}

DefaultProperties
{
     bHeadTrackInstigator=true
}
