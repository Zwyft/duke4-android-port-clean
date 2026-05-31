//=============================================================================
// dnTeamGameHUD
// Created by:
// Edited by: Krispy
// Edited on: 1/10/2023
//
// Changelog:
//	   1/10/2023 - Removed credits system.
//=============================================================================
class dnTeamGameHUD extends dnDeathmatchGameHUD;

var     localized string    	TeamName[4];
var()   color               	TeamColor[4];
var		localized string		CanPlantBombString;
var		localized string		HasBombString;

//============================================================================
//PostRender
//============================================================================
simulated function PostRender( Canvas C )
{
	Super.PostRender( C );

	if ( !bIsSpectator && !bHideHUD && PlayerOwner.bCanPlantBomb )
		DrawPlantBomb( C );	
	
	if ( !bIsSpectator && !bHideHUD && ( PlayerOwner.PlayerReplicationInfo != None ) && ( PlayerOwner.PlayerReplicationInfo.bHasBomb ) )
		DrawHasBomb( C );

	if ( !bIsSpectator && !bHideHUD && PlayerOwner.Health > 0 )
		DrawMyClass( C );

	// Team Game Synopsis
	/*if ( PlayerPawn( Owner ) != None )
	{
		if ( ( PlayerPawn( Owner ).GameReplicationInfo != None ) && 
             ( PlayerPawn( Owner ).GameReplicationInfo.bTeamGame ) )
        {
		    DrawTeamGameSynopsis( C );
        }
	}*/
}

//============================================================================
// DrawIdentifyInfo
//============================================================================
simulated function DrawIdentifyInfo( Canvas C, float PosX, float PosY )
{
	local float XL, YL, XOffset;
	local string N;
	local Color DrawColor;

	if ( !TraceIdentify( C ) )
		return;

	C.Font		= MyFont;
	C.Style		= ERenderStyle.STY_Translucent;
	DrawColor	= WhiteColor;
	XOffset		= 0.0;
	
	N = IdentifyTarget.PlayerReplicationInfo.PlayerName;
	
	if ( PlayerPawn( Owner ).GameReplicationInfo != None )
		DrawColor = TeamColor[IdentifyTarget.PlayerReplicationInfo.Team];
	
	C.StrLen( N, XL, YL );
	XOffset = C.ClipX/2 - XL/2;
	C.SetPos( XOffset, ( C.ClipY / 2 ) - 50 );
	
	if ( N != "" )
	{		
		C.DrawColor.R = DrawColor.R * ( IdentifyFadeTime / 3.0 );
		C.DrawColor.G = DrawColor.G * ( IdentifyFadeTime / 3.0 );
		C.DrawColor.B = DrawColor.B * ( IdentifyFadeTime / 3.0 );

		C.DrawText( N );
	}

	C.Style = 1;
	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
}

//============================================================================
// DrawPlantBomb
//============================================================================
simulated function DrawPlantBomb( Canvas C )
{
	local int   i;
	local float XL, YL;

	C.DrawColor    = TextColor;
	C.bCenter      = true;
	C.Font         = MyFont;
	
	C.StrLen("TEST", XL, YL);
	
	C.SetPos(0, 0.75 * C.ClipY - (3*YL) );
	C.DrawText( CanPlantBombString );

	C.bCenter      = false;
	C.DrawColor.R  = 255;
	C.DrawColor.G  = 255;
	C.DrawColor.B  = 255;
}


//============================================================================
//DrawHasBomb
//============================================================================
simulated function DrawHasBomb( Canvas C )
{
	local int   i;
	local float XL, YL;

	C.DrawColor    = TextColor;	
	C.Font         = MyFont;
	
	C.StrLen( HasBombString, XL, YL );
	
	C.SetPos( (C.ClipX - XL) * 0.5, (0.025 * C.ClipY) + 30 );	// ToDo: make sure it is perfectly centered
	C.DrawText( HasBombString );

	//C.bCenter      = false;
	C.DrawColor.R  = 255;
	C.DrawColor.G  = 255;
	C.DrawColor.B  = 255;
}

//============================================================================
//DrawMyClass
//============================================================================
simulated function DrawMyClass( Canvas C )
{
	local int   i;
	local float XL, YL;
		
	if ( DukePlayer( Owner ) == None )
		return;

	C.DrawColor    = TextColor;	
	C.Font         = MyFont;
	
	C.StrLen( DukePlayer( Owner ).MyClassName, XL, YL );
	
	C.SetPos( (C.ClipX - XL) * 0.5, (0.025 * C.ClipY) + 50 );	// ToDo: make sure it is perfectly centered
	C.DrawText( DukePlayer( Owner ).MyClassName );

	//C.bCenter      = false;
	C.DrawColor.R  = 255;
	C.DrawColor.G  = 255;
	C.DrawColor.B  = 255;
}

//============================================================================
//DrawTeamGameSynopsis
//============================================================================
simulated function DrawTeamGameSynopsis( Canvas C )
{
	local dnTeamInfo TI;
	local float XL, YL;

	foreach AllActors( class'dnTeamInfo', TI )
	{
		if ( TI.Size > 0 )
		{
			C.Font			= SmallFont;
			C.DrawColor	= TeamColor[TI.TeamIndex]; 
			C.StrLen( TeamName[TI.TeamIndex], XL, YL );
			C.SetPos( 0, 100 + 16 * TI.TeamIndex );
			C.DrawText( TeamName[TI.TeamIndex], false );
			C.SetPos( XL, 100 + 16 * TI.TeamIndex );
			C.DrawText( int( TI.Score ), false );
		}
	}

	C.DrawColor.R = 255;
	C.DrawColor.G = 255;
	C.DrawColor.B = 255;
}


DefaultProperties
{
    TeamName(0)="Humans: "
    TeamName(1)="Bugs: "
    TeamColor(0)=(R=255,G=0,B=0)
    TeamColor(1)=(R=0,G=0,B=255)
	CanPlantBombString="Set us up the Bomb."
	HasBombString="You have the bomb."
}