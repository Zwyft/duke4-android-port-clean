class dnTeamGame_LMS extends dnTeamGame_Bomb;

//================================================================================
//InitGame
//================================================================================
event InitGame( string Options, out string Error )
{
	Super.InitGame( Options, Error );
}

//================================================================================
//ScoreKill
//================================================================================
function ScoreKill(pawn Killer, pawn Other)
{
	// Kills take away a player's score.  When their score <= 0 they will not respawn.
	if ( Other != None )
	{
		if (Other.PlayerReplicationInfo.Score > 0)
			Other.PlayerReplicationInfo.Score -= 1;

		Other.PlayerReplicationInfo.Deaths += 1;
	}

	if ( ( Killer != Other ) && ( Killer != None ) )
	{
		Killer.PlayerReplicationInfo.Kills   += 1;
		Killer.PlayerReplicationInfo.Credits += 1;
	}

	BaseMutator.ScoreKill( Killer, Other );

	CheckEndRound();
}	

//================================================================================
//RestartPlayer
//================================================================================
function bool RestartPlayer( Pawn P )	
{			
	// Only do this stuff if the player is going into waiting	

	// Score < 1 means you're out
	if ( P.PlayerReplicationInfo.Score < 1 )
	{	
		P.Enemy               = None;
		P.RotateToDesiredView = false;

		P.UnShrink();

		if ( PlayerPawn( P ) != None )
		{
			PlayerPawn( P ).EnterWaiting();

			//PlayerPawn( P ).ServerTimeStamp     = 0;
			//PlayerPawn( P ).TimeMargin          = 0;
		}
		return false;
	}
	else
	{
		return Super(dnTeamGame).RestartPlayer( P );
	}
}

//================================================================================
//Login
//================================================================================
event playerpawn Login
(
	string				Portal,
	string				Options,
	out string			Error,
	class<playerpawn>	SpawnClass
)
{
	local playerpawn NewPlayer;
	local Pawn P;

	NewPlayer = Super.Login(Portal, Options, Error, SpawnClass);
	
	NewPlayer.PlayerReplicationInfo.Score = NumLives;

	if ( ( NewPlayer != None ) && !NewPlayer.IsSpectating() )
	{				
		// match already started, so go into waiting mode
		if ( bStartMatch )
			NewPlayer.EnterWaiting();		
	}

	return NewPlayer;
}

//================================================================================
//CheckEndRound
//================================================================================
function CheckEndRound()
{
	local Pawn	p;	
	local int   numAlive[2];

	if ( bGameEnded || bRoundEnded )
		return;

	// Count up the number of players alive on both teams
	for ( p=Level.PawnList; p!=None; p=p.nextPawn )
	{
		if ( p.bIsPlayer )
		{
			if ( p.PlayerReplicationInfo.Score > 0 )
			{
				numAlive[p.PlayerReplicationInfo.Team]++;
			}
		}
	}

	Log( "dnTeamGame_LMS::CheckEndRound: Num Human Alive:" @ numAlive[HUMAN] @ "Num Bug Alive:" @ numAlive[BUG] );

	// End the game if there is only one team alive, or neither team alive
	if ( ( numAlive[HUMAN] > 0 && numAlive[BUG] < 1 ) )
		EndRound( HUMAN );
	else if ( ( numAlive[HUMAN] < 1 && numAlive[BUG] > 0 ) )
		EndRound( BUG );
	else if ( ( numAlive[HUMAN] < 1 && numAlive[BUG] < 1 ) )
		EndRound( -1 );
}

//================================================================================
//EndMatch
//================================================================================
function EndMatch( optional string Reason )
{
	// Tied if we hit the time limit
	if ( Reason == "timelimit" )
		EndRound( -1 );
}

//================================================================================
//CleanupLevel
//================================================================================
function CleanupLevel()
{
	local Actor a;

	foreach AllActors( class 'Actor', a )
	{
        if ( a.IsA( 'dnCarcass' ) )
            a.Destroy();
	}
}

//================================================================================
//StartMatch
//================================================================================
function StartMatch()
{
	local Pawn		P;

	bRoundEnded = false;

	RemainingTime = 60 * MatchTimeLimit;
	GameReplicationInfo.RemainingTime = RemainingTime;

	ClassChangeTime = Level.TimeSeconds + default.ClassChangeTime;

	// Give all players Lives
	for ( P = Level.PawnList; P!=None; P=P.nextPawn )
    {
		if ( P.bIsPlayer && P.IsA( 'PlayerPawn') )
		{
			PlayerPawn( P ).ResetInventory();
			P.PlayerReplicationInfo.Score   = NumLives;	
		}
	}

    Super(dnTeamGame).StartMatch();

	// Cleanup the level from the last round
	CleanupLevel();
}

//================================================================================
//EndRound
//================================================================================
function EndRound( int WinningTeam )
{
	bRoundEnded = true;

	BroadcastLocalizedMessage( class'dnTeamGameMessage', WinningTeam );

	// -1 means a tie, otherwise the winning team is passed in.
	if ( WinningTeam >= 0 )
		Teams[WinningTeam].Score += 1;

	// Do a restart on the round after a bit of time.  We must Reset the classes before
	// we restart the match
	SetCallbackTimer( ResetClassTime, false, 'ResetClasses' );
	SetCallbackTimer( RoundDelayTime, false, 'StartMatch'	);
}

//================================================================================
//CanStartMatch
//================================================================================
function bool CanStartMatch()
{
	if ( !bCanStartMatch )
		return false;

    return true;
}

//===============================================================
//dnTeamGame_LMS::DefaultProperties
//===============================================================
DefaultProperties
{
    GameName="BH - Last Man Standing"
    MapPrefix="BH-LMS-"
    BeaconName="BH-LMS"
	StartUpMessage="Work with your teammates to whipe out the enemy team!"

	// Classes to use
	//RulesMenuType="dnWindow.UDukeMultiRulesSC"
	MapListType=class'dnGame.dnTeamGameLMSMapList'
}
