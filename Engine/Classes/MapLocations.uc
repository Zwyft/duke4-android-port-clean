//=============================================================================
// MapLocations
//=============================================================================
class MapLocations extends Info
	native
	transient;

// User defined map data
struct native MapInfoData
{
	var config string		Location;
	var config string		Name;
	var config string		URL;
	var config string		SShot;
	var config bool			Enabled;
};

var() config int			NumMaps;
var() config MapInfoData	Maps[128];
var() config float			ScrollSpeed;

//==========================================================================================
//	DefaultProperties
//==========================================================================================
DefaultProperties
{
	ScrollSpeed=7;
	NumMaps = 1;
	Maps[0]=(Location="Intro",Name="The Lady Killer",URL="!e1c0_1",SShot="!z1l0_1",Enabled=true);
}