class dnCoopGame extends dnDeathmatchGame;

var Actor SpeechCoordinator;
var bool bGruntSpeechDisabled;
var() bool bNoPistol;

var Actor SpeechCoordinatorSwat;
var Actor SpeechCoordinatorSnipers;
var Actor SpeechCoordinatorSnatched;
var Actor SpeechCoordinatorAlien;
var Actor SpeechCoordinatorMale;
var Actor SpeechCoordinatorFemale;
var Actor SpeechCoordinatorPig;

var(Settings)	int			NumLives;
var(Settings)	float		RoundDelayTime;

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
		Killer.PlayerReplicationInfo.Kills   += 1;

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
			PlayerPawn( P ).EnterWaiting();

		return false;
	}
	else
		return Super.RestartPlayer( P );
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

	return NewPlayer;
}

//===============================================================
//PreBeginPlay
//===============================================================
function PreBeginPlay()
{
	//I chose to initalize all speech coordinators at pre-level start. Theres probably a better way to do this. But now non-spawnpoint based npcs should play audio -w4s9
	local class<Actor> SpeechController;
	SpeechController = class<Actor>(DynamicLoadObject( "dnai.EDFSpeechCoordinator", class'Class' ) );

	SpeechCoordinatorSwat = Spawn( SpeechController );
	SpeechController = class<Actor>(DynamicLoadObject( "dnai.SniperSpeechCoordinator", class'Class' ) );
	SpeechCoordinatorSnipers= Spawn( SpeechController );
	SpeechController = class<Actor>(DynamicLoadObject( "dnai.SnatchedSpeechCoordinator", class'Class' ) );
	SpeechCoordinatorSnatched= Spawn( SpeechController );
	SpeechController = class<Actor>(DynamicLoadObject( "dnai.PigSpeechCoordinator", class'Class' ) );
	SpeechCoordinatorPig = Spawn( SpeechController );
	SpeechController = class<Actor>(DynamicLoadObject( "dnai.AlienSpeechCoordinator", class'Class' ) );
	SpeechCoordinatorAlien = Spawn( SpeechController );
	SpeechController = class<Actor>(DynamicLoadObject( "dnai.HumanMaleSpeechCoordinator", class'Class' ) );
	SpeechCoordinatorMale = Spawn( SpeechController );
	SpeechController = class<Actor>(DynamicLoadObject( "dnai.HumanFemaleSpeechCoordinator", class'Class' ) );
	SpeechCoordinatorFemale = Spawn( SpeechController );

	Super.PreBeginPlay();
}

//===============================================================
//PostBeginPlay
//===============================================================
function PostBeginPlay()
{
	local Info I, TestI;
	local class<Actor> SpeechController;	
	
	foreach allactors( class'Info', I )
	{
		if( I != None && I.IsA( 'EDFSpeechCoordinator' ) )
			TestI = I;
	}

	if( TestI == None )
	{
		SpeechController = class<Actor>(DynamicLoadObject( "dnai.EDFSpeechCoordinator", class'Class' ) );
		if( SpeechController != None )
			SpeechCoordinator = Spawn( SpeechController );
	}
	
	Super.PostBeginPlay();
}

//================================================================================
//CheckEndRound
//================================================================================
function CheckEndRound()
{
	local Pawn	p;	
	local int   numAlive;

	if ( bGameEnded || bRoundEnded )
		return;

	// Count up the number of players alive on both teams
	for ( p=Level.PawnList; p!=None; p=p.nextPawn )
	{
		if ( p.bIsPlayer )
		{
			if ( p.PlayerReplicationInfo.Score > 0 )
				numAlive++;
		}
	}

	Log( "dnCoopGame::CheckEndRound: Num Human Alive:" @ numAlive );

	// End the game if everyone is death
    if ( numAlive < 1 )
		EndRound( "AllDeath" );
}

//================================================================================
//EndMatch
//================================================================================
function EndMatch( optional string Reason )
{
    //ToDO: Check if we hit a transition trigger
}

//================================================================================
//StartMatch
//================================================================================
function StartMatch()
{
	local Pawn		P;

	bRoundEnded = false;

	// Give all players Lives
	for ( P = Level.PawnList; P!=None; P=P.nextPawn )
    {
		if ( P.bIsPlayer && P.IsA( 'PlayerPawn') )
		{
			PlayerPawn( P ).ResetInventory();
			P.PlayerReplicationInfo.Score   = NumLives;	
		}
	}

	Super.StartMatch();
}

//================================================================================
//EndRound
//================================================================================
function EndRound( string Reason )
{
	local Pawn P;

	bRoundEnded = true;
    bPlayDeathSequence = true;

    // Restart the game in the case of everyone dying
    if (Reason == "AllDeath")
        RestartGame();
	
    // Do a restart on the round after a bit of time.
	SetCallbackTimer( RoundDelayTime, false, 'StartMatch'	);
}

//===============================================================
//AddDefaultInventory
//===============================================================
function AddDefaultInventory( pawn InventoryPawn )
{
    local Inventory Inv;

	Super(GameInfo).AddDefaultInventory( InventoryPawn );

	// Pistol
	if ( !bNoPistol )
		GiveWeaponTo( InventoryPawn, class'pistol', true );

	// Todo List
	// Mod authors: We decided not to implement an objectives list system, so this is only partially implemented and not enabled.
	// You might be able to trace through all the elements of the objectives/todo list code and do something with it.
	// Perhaps modeling your own objectives system after it.
	Inv = spawn(class'ToDoList');
	Inv.GiveTo( InventoryPawn );
}

//================================================================================
//CanStartMatch
//================================================================================
function bool CanStartMatch()
{
	return true;
}

//===============================================================
//DefaultProperties
//===============================================================
DefaultProperties
{
    MaxPlayers=64
    bRestartLevel=true
	GameName="Cooperative Match"    
	DefaultWeapon=class'dnGame.mightyfoot'
	MapPrefix="!"
	BeaconName="!"
	bPlayStartLevelSequence=true
	bMeshAccurateHits=true
    NumLives=1
    RoundDelayTime=8	// Seconds

	// Game messages
    GameGoal="reach the end of the level."
	StartUpMessage="Work with your teammates and reach the end of the level!"

    bCoopWeaponMode=true
    FragLimit=0 // No Frags!!
    CountDown=0 // No Time Limit!!
    TimeLimit=0
	bStartMatch=true
	FallingDamageScale=1.0
	bPlayStinger=true
	bSearchBodies=true
	bOverridePlayerClass=false
	bValidateSkins=true
    bNoMonsters=false
}
