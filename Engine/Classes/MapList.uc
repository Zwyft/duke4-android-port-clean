//=============================================================================
// MapList
// Created by:
// Edited by: Krispy
// Edited on: 1/9/2023
//
// Contains a list of maps to cycle through
//
// Changelog:
//	   1/9/2023 - Fixed map extension.
//=============================================================================
class MapList extends Info;

var(Maps) config string Maps[32];
var config int MapNum;

function string GetNextMap()
{
	local string CurrentMap;
	local int i;

	CurrentMap = GetURLMap();
	if ( CurrentMap != "" )
	{
		if ( Right(CurrentMap,4) ~= ".dnf" )
			CurrentMap = CurrentMap;
		else
			CurrentMap = CurrentMap$".dnf";

		for ( i=0; i<ArrayCount(Maps); i++ )
		{
			if ( CurrentMap ~= Maps[i] )
			{
				MapNum = i;
				break;
			}
		}
	}

	// search vs. w/ or w/out .dnf extension

	MapNum++;
	if ( MapNum > ArrayCount(Maps) - 1 )
		MapNum = 0;
	if ( Maps[MapNum] == "" )
		MapNum = 0;

	SaveConfig();
	return Maps[MapNum];
}