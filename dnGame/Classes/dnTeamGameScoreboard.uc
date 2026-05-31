//=============================================================================
// dnTeamGameScoreBoard
// Created by:
// Edited by: Krispy
// Edited on: 1/8/2023
//
// Changelog:
//	   1/8/2023 - Renamed dnDeathmatchGameReplicationInfo -> dnGameReplicationInfo
//=============================================================================
class dnTeamGameScoreBoard extends dnDeathmatchGameScoreboard;

var		localized string				TeamName[4];
var		localized string				OrdersString, InString;
var		localized string				PlayersNotShown;
var()	color							TeamColor[4];
var()	color							AltTeamColor[4];
var		PlayerReplicationInfo			OwnerInfo;
var		dnGameReplicationInfo	OwnerGame;

//=============================================================================
//ShowScores
//=============================================================================
function ShowScores( canvas Canvas )
{
	local PlayerReplicationInfo PRI;
	local int PlayerCount, i;
	local int LoopCountTeam[4];
	local float XL, YL, XOffset, YOffset, XStart;
	local int PlayerCounts[4];
	local int LongLists[4];
	local int BottomSlot[4];
	local font CanvasFont;

	OwnerInfo = Pawn(Owner).PlayerReplicationInfo;
	OwnerGame = dnGameReplicationInfo(PlayerPawn(Owner).GameReplicationInfo);
	Canvas.Style = ERenderStyle.STY_Normal;

	// Initialize fonts
    if ( !bInitFonts )
    {
        InitFonts(Canvas);
        bInitFonts = true;
    }

	// Header
	DrawHeader(Canvas);

	for ( i=0; i<32; i++ )
		Ordered[i] = None;

	for ( i=0; i<32; i++ )
	{
		if (PlayerPawn(Owner).GameReplicationInfo.PRIArray[i] != None)
		{
			PRI = PlayerPawn(Owner).GameReplicationInfo.PRIArray[i];
			if (!PRI.bIsSpectator || PRI.bWaitingPlayer)
			{
				Ordered[PlayerCount] = PRI;
				PlayerCount++;
				PlayerCounts[PRI.Team]++;
			}
		}
	}

	SortScores(PlayerCount);
	SetFontSize(Canvas, FS_Medium);
	Canvas.TextSize("TEXT", XL, YL, FontScaleX, FontScaleY);
	ScoreStart = Canvas.CurY + YL*2;

	for ( I=0; I<PlayerCount; I++ )
	{
		if ( Ordered[I].Team % 2 == 0 )
			XOffset = (Canvas.ClipX / 4) - (Canvas.ClipX / 8);
		else
			XOffset = ((Canvas.ClipX / 4) * 3) - (Canvas.ClipX / 8);

		Canvas.TextSize("TEXT", XL, YL, FontScaleX, FontScaleY);
		Canvas.DrawColor = AltTeamColor[Ordered[I].Team];
		YOffset = ScoreStart + (LoopCountTeam[Ordered[I].Team] * YL) + 2;
		if (( Ordered[I].Team > 1 ) && ( PlayerCounts[Ordered[I].Team-2] > 0 ))
		{
			BottomSlot[I] = 1;
			YOffset = ScoreStart + YL*11 + LoopCountTeam[Ordered[I].Team]*YL;
		}

		// Draw Name and Ping
		if ((BottomSlot[I] == 0) && (PlayerCounts[Ordered[I].Team+2] == 0))
		{
			LongLists[Ordered[I].Team] = 1;
			DrawNameAndPing( Canvas, Ordered[I], XOffset, YOffset);
		} else if (LoopCountTeam[Ordered[I].Team] < 8)
			DrawNameAndPing( Canvas, Ordered[I], XOffset, YOffset);
		LoopCountTeam[Ordered[I].Team] += 2;
	}

	for ( i=0; i<4; i++ )
	{
		SetFontSize(Canvas, FS_Medium);
		if ( PlayerCounts[i] > 0 )
		{
			if ( i % 2 == 0 )
				XOffset = (Canvas.ClipX / 4) - (Canvas.ClipX / 8);
			else
				XOffset = ((Canvas.ClipX / 4) * 3) - (Canvas.ClipX / 8);
			YOffset = ScoreStart - YL + 2;

			if ( i > 1 )
				if (PlayerCounts[i-2] > 0)
					YOffset = ScoreStart + YL*10;

			Canvas.DrawColor = TeamColor[i];
			Canvas.SetPos(XOffset, YOffset);
			Canvas.TextSize(TeamName[i], XL, YL, FontScaleX, FontScaleY);
			Canvas.DrawText(TeamName[i], false,,,FontScaleX, FontScaleY);
			Canvas.TextSize(int(OwnerGame.Teams[i].Score), XL, YL, FontScaleX, FontScaleY);
			Canvas.SetPos(XOffset + (Canvas.ClipX/4) - XL, YOffset);
			Canvas.DrawText(int(OwnerGame.Teams[i].Score), false,,,FontScaleX, FontScaleY);
				
			if ( PlayerCounts[i] > 4 )
			{
				if ( i < 2 )
					YOffset = ScoreStart + YL*8;
				else
					YOffset = ScoreStart + YL*19;
				SetFontSize(Canvas, FS_Small);
				Canvas.SetPos(XOffset, YOffset);
				if (LongLists[i] == 0)
					Canvas.DrawText(PlayerCounts[i] - 4 @ PlayersNotShown, false,,,FontScaleX, FontScaleY);
			}
		}
	}

	// Trailer
	SetFontSize(Canvas, FS_Small);
	DrawTrailer(Canvas);

	Canvas.DrawColor = WhiteColor;
}

//=============================================================================
//DrawScore
//=============================================================================
function DrawScore(Canvas Canvas, float Score, float XOffset, float YOffset)
{
	local float XL, YL;

	Canvas.TextSize(Score, XL, YL, FontScaleX, FontScaleY);
	Canvas.SetPos(XOffset + (Canvas.ClipX/4) - XL, YOffset);
	Canvas.DrawText(Score, false);
}

//=============================================================================
//DrawNameAndPing
//=============================================================================
function DrawNameAndPing(Canvas Canvas, PlayerReplicationInfo PRI, float XOffset, float YOffset)
{
	local float XL, YL, XL2, YL2;
	local String S, O, L;
	local bool bAdminPlayer;
	local PlayerPawn PlayerOwner;
	local int Time;

	PlayerOwner = PlayerPawn(Owner);

	bAdminPlayer = PRI.bAdmin;

	// Draw Name
	if (PRI.PlayerName == PlayerOwner.PlayerReplicationInfo.PlayerName)
		Canvas.DrawColor = GoldColor;

	if ( bAdminPlayer )
		Canvas.DrawColor = WhiteColor;
	Canvas.SetPos(XOffset, YOffset);
	Canvas.DrawText(PRI.PlayerName, false,,,FontScaleX, FontScaleY);

	if (Canvas.ClipX > 512)
	{
		SetFontSize(Canvas, FS_Small);
		Canvas.DrawColor = WhiteColor;

		// Draw Time
		Time = Max(1, (Level.TimeSeconds + PlayerOwner.PlayerReplicationInfo.StartTime - PRI.StartTime)/60);
		Canvas.TextSize(TimeString$":     ", XL, YL, FontScaleX, FontScaleY);
		Canvas.SetPos(XOffset - XL - 6, YOffset);
		Canvas.DrawText(TimeString$":"@Time, false,,,FontScaleX, FontScaleY);

		if (Level.NetMode != NM_Standalone)
		{
			// Draw Ping
			Canvas.TextSize(PingString$":     ", XL2, YL2, FontScaleX, FontScaleY);
			Canvas.SetPos(XOffset - XL2 - 6, YOffset + (YL+1));
			Canvas.DrawText(PingString$":"@PRI.Ping, false,,,FontScaleX, FontScaleY);

			// Draw Packetloss
			Canvas.TextSize(LossString$":    %", XL, YL, FontScaleX, FontScaleY);
			Canvas.SetPos(XOffset - XL - 6, YOffset + (YL+1)*2);
			Canvas.DrawText(LossString$":"@PRI.PacketLoss, false,,,FontScaleX, FontScaleY);
		}

		SetFontSize(Canvas, FS_Medium);
	}

	// Draw Score
	if (PRI.PlayerName == PlayerOwner.PlayerReplicationInfo.PlayerName)
		Canvas.DrawColor = GoldColor;
	else
		Canvas.DrawColor = TeamColor[PRI.Team];

	DrawScore(Canvas, PRI.Score, XOffset, YOffset);
	//DrawScore(Canvas, PRI.Kills $"/"$ PRI.Deaths , XOffset, YOffset);

	if (Canvas.ClipX < 512)
		return;

	// Draw location, Order
	if ( PRI.Team == OwnerInfo.Team )
	{
		SetFontSize(Canvas, FS_Small);
		if ( PRI.PlayerLocation != None )
			L = PRI.PlayerLocation.LocationName;
		else if ( PRI.PlayerZone != None )
			L = PRI.PlayerZone.ZoneName;
		else 
			L = "";
		if ( L != "" )
		{
			L = InString@L;
			Canvas.TextSize(L, XL2, YL2, FontScaleX, FontScaleY);
			Canvas.SetPos(XOffset, YOffset + YL2*3 + 1);
			Canvas.DrawText(L, false,,,FontScaleX, FontScaleY);
		}

		SetFontSize(Canvas, FS_Medium);
	}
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

	Canvas.DrawText(GRI.GameName,,,,FontScaleX, FontScaleY);
	Canvas.TextSize("Test", XL, YL, FontScaleX, FontScaleY);
	Canvas.SetPos(0, Canvas.CurY - YL);

	if ( GRI.GoalTeamScore > 0 )
	{
		Canvas.DrawText(FragGoal@GRI.GoalTeamScore,,,,FontScaleX, FontScaleY);
		Canvas.TextSize("Test", XL, YL, FontScaleX, FontScaleY);
		Canvas.SetPos(0, Canvas.CurY - YL);
	}

	if ( GRI.TimeLimit > 0 )
		Canvas.DrawText(TimeLimit@GRI.TimeLimit$":00",,,,FontScaleX, FontScaleY);
}

//=============================================================================
//DefaultProperties
//=============================================================================
DefaultProperties
{
	InString="Location:"
	OrdersString="Orders:"
	PlayersNotShown="Player[s] not shown."
	TeamName(0)="Human Team"
	TeamName(1)="Bug Team"
	TeamName(2)="EDF Team"
	TeamName(3)="Civilian Team"
	TeamColor(0)=(R=255,G=0,B=0)
	TeamColor(1)=(R=0,G=128,B=255)
	TeamColor(2)=(R=0,G=255,B=0)
	TeamColor(3)=(R=255,G=255,B=0)
	AltTeamColor(0)=(R=200,G=0,B=0)
	AltTeamColor(1)=(R=0,G=94,B=187)
	AltTeamColor(2)=(R=0,G=128,B=0)
	AltTeamColor(3)=(R=255,G=255,B=128)
}
