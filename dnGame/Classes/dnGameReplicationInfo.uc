//=============================================================================
// dnDeathmatchGameReplicationInfo
// Created by:
// Edited by: Krispy
// Edited on: 1/8/2022
//
// Changelog:
//	   1/8/2022 - Teams and GoalTeamScore are now being replicated
//				  and renamed dnDeathmatchGameReplicationInfo -> dnGameReplicationInfo
//=============================================================================
class dnGameReplicationInfo extends GameReplicationInfo;

var		int			TimeLimit;
var		int			FragLimit;
var     int         GoalTeamScore;
var		dnTeamInfo	Teams[2];
	
replication
{
	reliable if ( bNetInitial && ( Role==ROLE_Authority ) )
		Teams, FragLimit, TimeLimit, GoalTeamScore;
}