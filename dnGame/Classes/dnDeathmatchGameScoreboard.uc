//=============================================================================
// dnDeathmatchGameScoreBoard
// Created by:
// Edited by: Krispy
// Edited on: 1/8/2023
//
// Changelog:
//	   1/8/2023 - Renamed dnDeathmatchGameReplicationInfo -> dnGameReplicationInfo
//=============================================================================
class dnDeathmatchGameScoreBoard extends ScoreBoard;

var				Font					MyFont;
var				bool					bInitFonts;
var				PlayerReplicationInfo	Ordered[32];
var				localized string		MapTitle;
var				localized string		Author;
var				localized string		Restart;
var				localized string		Continue;
var				localized string		Ended;
var				localized string		ElapsedTime;
var				localized string		RemainingTime;
var				localized string		FragGoal;
var				localized string		TimeLimit;
var				localized string		PlayerString;
var				localized string		FragsString;
var				localized string		DeathsString;
var				localized string		PingString;
var				localized string		TimeString;
var				localized string		LossString;
var				localized string		FPHString;
var				float					ScoreStart;	// top allowed score start
var				bool					bTimeDown;
var				float					LargeFontScaleX;
var				float					LargeFontScaleY;
var				float					MediumFontScaleX;
var				float					MediumFontScaleY;
var				float					SmallFontScaleX;
var				float					SmallFontScaleY;
var				float					FontScaleX;
var				float					FontScaleY;
var             string					LastKilledByMessage;
var				Texture					LastKilledByIcon;

var enum EFontSize
{
	FS_Large,
	FS_Medium,
	FS_Small,
	FS_VerySmall,
} FontSize;

var color WhiteColor, RedColor, LightGreenColor, DarkGreenColor, 
		  GreenColor, CyanColor, BlueColor, GoldColor, PurpleColor, 
		  TurqColor, GrayColor, LightBlueColor, DarkBlueColor,
		  BlackColor, OrangeColor, BronzeColor, LightCyanColor, SilverColor;

//=============================================================================
//PostBeginPlay
//=============================================================================
function PostBeginPlay()
{
	Super.PostBeginPlay();
}

//=============================================================================
//InitFonts
//=============================================================================
function InitFonts( canvas C )
{
	MyFont = font'MainMenuFont';
}

//=============================================================================
//SetTextFont
//=============================================================================
function SetFontSize( Canvas C, EFontSize newSize )
{
	C.Font = MyFont;	

	switch ( newSize )
	{
		case FS_Large:
			FontScaleX = 1.5;
			FontScaleY = 1.5;
			break;
		case FS_Medium:
			FontScaleX = 1.0;
			FontScaleY = 1.0;
			break;
		case FS_Small:
			C.Font = C.SmallFont;
			FontScaleX = 1.0;
			FontScaleY = 1.0;
			break;
		case FS_VerySmall:
			FontScaleX = 0.5;
			FontScaleY = 0.5;
			break;
		default:
			break;
	}
}

//=============================================================================
//DrawHeader
//=============================================================================
function DrawHeader( canvas Canvas )
{
	local GameReplicationInfo GRI;
	local float XL, YL;
	local font CanvasFont;

	Canvas.DrawColor = WhiteColor;
	GRI = PlayerPawn(Owner).GameReplicationInfo;
	ScoreStart	= 58.0 / 768.0 * Canvas.ClipY;
	Canvas.bCenter	= true;

	SetFontSize(Canvas, FS_Medium);
	Canvas.TextSize("Test", XL, YL, FontScaleX, FontScaleY);

	if ( GRI.GameEndedComments != "" )
	{
		Canvas.DrawColor = GoldColor;
		Canvas.SetPos(0, ScoreStart);
		Canvas.DrawText(GRI.GameEndedComments, true,,,FontScaleX, FontScaleY);
	}
	else
	{
		Canvas.SetPos(0, ScoreStart);
		DrawVictoryConditions(Canvas);
	}

	Canvas.bCenter = false;
	Canvas.Font = CanvasFont;
}

//=============================================================================
//DrawVictoryConditions
//=============================================================================
function DrawVictoryConditions(Canvas Canvas)
{
	local dnGameReplicationInfo GRI;
	local float XL, YL;

	GRI = dnGameReplicationInfo(PlayerPawn(Owner).GameReplicationInfo);

	if ( GRI == None )
		return;

	SetFontSize(Canvas, FS_Medium);

	Canvas.DrawColor = WhiteColor;
	Canvas.DrawText(GRI.GameName,,,,FontScaleX, FontScaleY);
	Canvas.TextSize("Test", XL, YL, FontScaleX, FontScaleY);

	Canvas.SetPos(0, Canvas.CurY - YL + 8);

	if (LastKilledByMessage != "")
	{
		Canvas.DrawColor = RedColor;
		Canvas.DrawText(LastKilledByMessage,,,,FontScaleX, FontScaleY);
		Canvas.SetPos(0, Canvas.CurY - YL);
		Canvas.DrawColor = WhiteColor;
	}

	if (GRI.FragLimit > 0)
	{
		Canvas.DrawText(FragGoal @ GRI.FragLimit,,,,FontScaleX, FontScaleY);
		Canvas.TextSize("Test", XL, YL, FontScaleX, FontScaleY);
		Canvas.SetPos(0, Canvas.CurY - YL);			
	}

	if (GRI.TimeLimit > 0)
		Canvas.DrawText( TimeLimit @ GRI.TimeLimit$":00",,,,FontScaleX, FontScaleY );

}

//============================================================================
//TwoDigitString
//============================================================================
function string TwoDigitString(int Num)
{
	if ( Num < 10 )
		return "0"$Num;
	else
		return string(Num);
}

//=============================================================================
//DrawTrailer
//=============================================================================
function DrawTrailer( canvas Canvas )
{
	local int Hours, Minutes, Seconds;
	local float XL, YL;
	local PlayerPawn PlayerOwner;

	Canvas.bCenter = true;
	Canvas.StrLen("Test", XL, YL);
	Canvas.DrawColor = WhiteColor;
	PlayerOwner = PlayerPawn(Owner);

	Canvas.SetPos(0, Canvas.ClipY - 2 * YL);
	Canvas.DrawText(PlayerOwner.GameReplicationInfo.GameName@MapTitle@Level.Title, true);
	Canvas.SetPos(0, Canvas.ClipY - YL);

	if ( bTimeDown || (PlayerOwner.GameReplicationInfo.RemainingTime > 0) )
	{
		bTimeDown = true;
		if ( PlayerOwner.GameReplicationInfo.RemainingTime <= 0 )
			Canvas.DrawText(RemainingTime@"00:00", true,,,FontScaleX, FontScaleY);
		else
		{
			Minutes = PlayerOwner.GameReplicationInfo.RemainingTime/60;
			Seconds = PlayerOwner.GameReplicationInfo.RemainingTime % 60;
			Canvas.DrawText(RemainingTime@TwoDigitString(Minutes)$":"$TwoDigitString(Seconds), true,,,FontScaleX, FontScaleY);
		}
	}
	else
	{
		Seconds = PlayerOwner.GameReplicationInfo.ElapsedTime;
		Minutes = Seconds / 60;
		Hours   = Minutes / 60;
		Seconds = Seconds - (Minutes * 60);
		Minutes = Minutes - (Hours * 60);
		Canvas.DrawText(ElapsedTime@TwoDigitString(Hours)$":"$TwoDigitString(Minutes)$":"$TwoDigitString(Seconds), true,,,FontScaleX, FontScaleY);
	}

	if ( PlayerOwner.GameReplicationInfo.GameEndedComments != "" )
	{
		Canvas.bCenter = true;
		Canvas.StrLen("Test", XL, YL);
		Canvas.SetPos(0, Canvas.ClipY - Min(YL*6, Canvas.ClipY * 0.1));
		Canvas.DrawColor = GreenColor;
		if ( Level.NetMode == NM_Standalone )
			Canvas.DrawText(Ended@Continue, true,,,FontScaleX, FontScaleY);
		else
			Canvas.DrawText(Ended, true,,,FontScaleX, FontScaleY);
	}
	else if ( (PlayerOwner != None) && (PlayerOwner.Health <= 0) )
	{
		Canvas.bCenter = true;
		Canvas.StrLen("Test", XL, YL);
		Canvas.SetPos(0, Canvas.ClipY - Min(YL*6, Canvas.ClipY * 0.1));
		Canvas.DrawColor = GreenColor;
		Canvas.DrawText(Restart, true,,,FontScaleX, FontScaleY);
	}
	Canvas.bCenter = false;
}

//=============================================================================
//DrawCategoryHeaders
//=============================================================================
function DrawCategoryHeaders(Canvas Canvas)
{
	local float Offset, XL, YL;

	SetFontSize(Canvas, FS_Medium);

	Offset = Canvas.CurY;
	Canvas.DrawColor = WhiteColor;

	Canvas.TextSize(PlayerString, XL, YL, FontScaleX, FontScaleY);
	Canvas.SetPos((Canvas.ClipX / 8)*2 - XL/2, Offset);
	Canvas.DrawText(PlayerString,,,,FontScaleX, FontScaleY);

	Canvas.TextSize(FragsString, XL, YL, FontScaleX, FontScaleY);
	Canvas.SetPos((Canvas.ClipX / 8)*5 - XL/2, Offset);
	Canvas.DrawText(FragsString,,,,FontScaleX, FontScaleY);

	Canvas.TextSize(DeathsString, XL, YL, FontScaleX, FontScaleY);
	Canvas.SetPos((Canvas.ClipX / 8)*6 - XL/2, Offset);
	Canvas.DrawText(DeathsString,,,,FontScaleX, FontScaleY);
}

//=============================================================================
//DrawNameAndPing
//=============================================================================
function DrawNameAndPing(Canvas Canvas, PlayerReplicationInfo PRI, float XOffset, float YOffset)
{
	local float XL, YL, XL2, YL2, XL3, YL3;
	local Font CanvasFont;
	local bool bLocalPlayer;
	local PlayerPawn PlayerOwner;
	local int Time;

	SetFontSize(Canvas, FS_Medium);

	PlayerOwner = PlayerPawn(Owner);

	bLocalPlayer = (PRI.PlayerName == PlayerOwner.PlayerReplicationInfo.PlayerName);

	// Draw Name
	if ( PRI.bAdmin )
		Canvas.DrawColor = WhiteColor;
	else if ( bLocalPlayer ) 
		Canvas.DrawColor = GoldColor;
	else 
		Canvas.DrawColor = CyanColor;

	Canvas.SetPos(Canvas.ClipX * 0.1875, YOffset);
	Canvas.DrawText(PRI.PlayerName,,,,FontScaleX, FontScaleY);

	Canvas.TextSize("0000", XL, YL, FontScaleX, FontScaleY);

	// Draw Score
	if ( !bLocalPlayer )
		Canvas.DrawColor = LightCyanColor;

	Canvas.TextSize( int(PRI.Score), XL2, YL, FontScaleX, FontScaleY );
	Canvas.SetPos( Canvas.ClipX * 0.625 + XL * 0.5 - XL2, YOffset );
	Canvas.DrawText( int(PRI.Score),false,,,FontScaleX, FontScaleY );

	// Draw Deaths
	Canvas.TextSize( PRI.Deaths, XL2, YL, FontScaleX, FontScaleY );
	Canvas.SetPos( Canvas.ClipX * 0.75 + XL * 0.5 - XL2, YOffset );
	Canvas.DrawText( PRI.Deaths,false,,,FontScaleX, FontScaleY );

	SetFontSize(Canvas, FS_Small);

	if ( (Canvas.ClipX > 512) && (Level.NetMode != NM_Standalone) )
	{
		Canvas.DrawColor = WhiteColor;

		// Draw Time
		Time = Max(1, (Level.TimeSeconds + PlayerOwner.PlayerReplicationInfo.StartTime - PRI.StartTime)/60);
		Canvas.TextSize( TimeString$": 999", XL3, YL3, FontScaleX, FontScaleY );
		Canvas.SetPos( Canvas.ClipX * 0.75 + XL, YOffset );
		Canvas.DrawText( TimeString$":"@Time,false,,,FontScaleX, FontScaleY );

		// Draw FPH
		Canvas.TextSize( FPHString$": 999", XL2, YL2, FontScaleX, FontScaleY );
		Canvas.SetPos( Canvas.ClipX * 0.75 + XL, YOffset + 0.5 * YL );
		Canvas.DrawText( FPHString$": "@int(60 * PRI.Score/Time),false,,,FontScaleX, FontScaleY );

		XL3 = FMax(XL3, XL2);
		// Draw Ping
		Canvas.SetPos( Canvas.ClipX * 0.75 + XL + XL3 + 16, YOffset );
		Canvas.DrawText( PingString$":"@PRI.Ping,false,,,FontScaleX, FontScaleY );

		// Draw Packetloss
		Canvas.SetPos( Canvas.ClipX * 0.75 + XL + XL3 + 16, YOffset + 0.5 * YL );
		Canvas.DrawText( LossString$":"@PRI.PacketLoss$"%",false,,,FontScaleX, FontScaleY );
	}
}

//=============================================================================
//SortScores
//=============================================================================
function SortScores(int N)
{
	local int I, J, Max;
	local PlayerReplicationInfo TempPRI;
	
	for ( I=0; I<N-1; I++ )
	{
		Max = I;
		for ( J=I+1; J<N; J++ )
		{
			if ( Ordered[J].Score > Ordered[Max].Score )
				Max = J;
			else if ((Ordered[J].Score == Ordered[Max].Score) && (Ordered[J].Deaths < Ordered[Max].Deaths))
				Max = J;
			else if ((Ordered[J].Score == Ordered[Max].Score) && (Ordered[J].Deaths == Ordered[Max].Deaths) &&
					 (Ordered[J].PlayerID < Ordered[Max].Score))
				Max = J;
		}

		TempPRI = Ordered[Max];
		Ordered[Max] = Ordered[I];
		Ordered[I] = TempPRI;
	}
}

//=============================================================================
//ShowScores
//=============================================================================
function ShowScores( canvas Canvas )
{
	local PlayerReplicationInfo PRI;
	local int PlayerCount, i;
	local float XL, YL, Scale;
	local float YOffset, YStart;
	local font CanvasFont;

	// Save font
	CanvasFont	= Canvas.Font;

	Canvas.Style = ERenderStyle.STY_Normal;
    
    // Initialize fonts
    if ( !bInitFonts )
    {
        InitFonts( Canvas );
        bInitFonts = true;
    }

	// Header
	DrawHeader(Canvas);

	// Wipe everything.
	for ( i=0; i<ArrayCount(Ordered); i++ )
		Ordered[i] = None;

	for ( i=0; i<32; i++ )
	{
		if (PlayerPawn(Owner).GameReplicationInfo.PRIArray[i] != None)
		{
			PRI = PlayerPawn(Owner).GameReplicationInfo.PRIArray[i];
			if ( !PRI.bIsSpectator || PRI.bWaitingPlayer )
			{
				Ordered[PlayerCount] = PRI;
				PlayerCount++;
				if ( PlayerCount == ArrayCount(Ordered) )
					break;
			}
		}
	}
	SortScores(PlayerCount);
	
	Canvas.SetPos(0, 160.0/768.0 * Canvas.ClipY);

	DrawCategoryHeaders(Canvas);

	SetFontSize(Canvas, FS_Medium);
	Canvas.TextSize( "TEST", XL, YL, FontScaleX, FontScaleY );
	YStart = Canvas.CurY;
	YOffset = YStart;
	
	if ( PlayerCount > 15 )
		PlayerCount = FMin(PlayerCount, (Canvas.ClipY - YStart)/YL - 1);

	Canvas.SetPos(0, 0);
	for ( I=0; I<PlayerCount; I++ )
	{
		YOffset = YStart + I * YL;
		DrawNameAndPing( Canvas, Ordered[I], 0, YOffset );
	}

	// Restore Color and Font
	Canvas.DrawColor = WhiteColor;
	Canvas.Font = CanvasFont;

	// Trailer
	SetFontSize(Canvas, FS_Small);
	DrawTrailer(Canvas);
}

DefaultProperties
{
	PlayerString="Players"
	FragsString="Frags"
	DeathsString="Deaths"
	PingString="Ping"
	LossString="Loss"
	TimeString="Time"
	FPHString="FPH"
	MapTitle="in"
	Author="by"
	FragGoal="Frag Limit:"
	TimeLimit="Time Limit:"

	Restart="You are dead.  Hit [Fire] to respawn!"
	Ended="The match has ended."
	Continue=" Hit [Fire] to continue!"
	ElapsedTime="Elapsed Time: "
	RemainingTime="Remaining Time: "

	WhiteColor=(R=255,G=255,B=255)
	RedColor=(R=255,G=0,B=0)
	LightBlueColor=(R=0,G=0,B=128)
	DarkBlueColor=(R=0,G=0,B=64)
	BlueColor=(R=0,G=0,B=255)
	LightGreenColor=(R=0,G=128,B=0)
	DarkGreenColor=(R=32,G=64,B=32)
	GreenColor=(R=0,G=255,B=0)
	GoldColor=(R=255,G=255,B=0)
	SilverColor=(R=138,G=164,B=166)
	BronzeColor=(R=203,G=147,B=52)
	TurqColor=(R=0,G=128,B=255)
	GrayColor=(R=200,G=200,B=200)
	CyanColor=(R=0,G=255,B=255)
	LightCyanColor=(R=128,G=255,B=255)
	RedColor=(R=255,G=0,B=0)
	PurpleColor=(R=255,G=0,B=255)
	BlackColor=(R=0,G=0,B=0)
	OrangeColor=(R=255,G=144,B=0)

	LargeFontScaleX=0.5
	LargeFontScaleY=0.5
	MediumFontScaleX=0.4
	MediumFontScaleY=0.4
	SmallFontScaleX=0.2
	SmallFontScaleY=0.2	
	FontScaleX=1.0
	FontScaleY=1.0

	MyFont=font'MainMenuFont'
}
