//==========================================================================
// 
// FILE:			UDukeCheatsConsoleCW.uc
// 
// AUTHOR:			Jaycie Ewald
// 
// DESCRIPTION:		Cheats and Debug Commands menu
// 
//==========================================================================
class UDukeCheatsConsoleCW extends UDukeDialogClientWindow;

// blah
var UDukeCheatsConsoleWindow		Owner;

// menu state
var int								iCurrentTab;
var bool							bMenuBuilt;
var bool							bMenuConsoleBuilt;
var bool							bMenuCheatsBuilt;
var bool							bMenuMapsBuilt;
var bool							bMenuChaptersBuilt;
var bool							bMenuSpawnListBuilt;

// tab buttons
var UWindowSmallButton				ButtonConsole;
var UWindowSmallButton				ButtonCheats;
var UWindowSmallButton				ButtonMaps;
var UWindowSmallButton				ButtonChapters;
var UWindowSmallButton				ButtonSpawnList;

// misc buttons
//var UWindowCheckbox					CheckboxUseAnimations;

// console menu
var UWindowConsoleTextAreaControl	ConsoleTextArea;
var UWindowEditControl				ConsoleEditControl;

// cheats menu
var	UDukeCheatsGrid					CheatsGrid;

// maps menu
var UWindowSmallButton				MapsLoadButton;
var UWindowSmallButton				MapsRefreshButton;

var UWindowLabelControl				MapsSearchPrefixLabel;
var UWindowEditControl				MapsSearchPrefixEdit;
var	UDukeMapsGrid					MapsGrid;

// chapters menu
var	UDukeChaptersGrid				ChaptersGrid;
var MapLocations					ChaptersData;

// spawnlist menu
struct SpawnListData
{
	// text
	var string						ActorTitle;
	var string						ActorClassname;
	// image
	var texture						Render;
	var int							PosX;
	var int							PosY;
};

var int								NumSpawnList;
var SpawnListData					SpawnList[256];

var	UDukeSpawnListGrid				SpawnListGrid;

// command menus
struct CommandsInfoData
{
	var string Command;
	var string Description;
};

// regular cheat commands
var int								NumCheatCommands;
var CommandsInfoData				CheatCommandsData[128];

//==========================================================================================
//	Created
//
//	Called when the window is initialized.
//==========================================================================================
function Created()
{
}

//==========================================================================================
//	AfterCreate
//
//	Called immediately after the window is initialized.
//==========================================================================================
function AfterCreate()
{
	BuildMenu();
}

//==========================================================================================
//	BuildMenu
//
//	Build everything in the menu.
//==========================================================================================
function BuildMenu()
{
	ButtonConsole = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	ButtonConsole.SetText("Console");
	ButtonConsole.SetHelpText("Go to ShadesOS Console.");

	ButtonCheats = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	ButtonCheats.SetText("Cheats");
	ButtonCheats.SetHelpText("Go to Cheats and Debug Commands menu.");

	ButtonMaps = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	ButtonMaps.SetText("Maps");
	ButtonMaps.SetHelpText("Go to Maps List menu.");

	ButtonChapters = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	ButtonChapters.SetText("Chapters");
	ButtonChapters.SetHelpText("Go to Chapters List menu.");

	ButtonSpawnList = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	ButtonSpawnList.SetText("SpawnList");
	ButtonSpawnList.SetHelpText("Go to SpawnList menu.");

	//CheckboxUseAnimations = UWindowCheckbox(CreateControl(class'UWindowCheckbox', 1, 1, 1, 1));
	//CheckboxUseAnimations.bChecked = false;
	//CheckboxUseAnimations.SetHelpText("Use open & close animations for console.");
	//CheckboxUseAnimations.SetFont(F_Normal);
	//CheckboxUseAnimations.Align = TA_Right;

	iCurrentTab = 1;
	BuildMenuConsole();

	// display a little welcome message
	ConsoleWelcome();

	bMenuBuilt = true;
}

//==========================================================================================
//	BuildMenuConsole
//
//	Build the console tab menu.
//==========================================================================================
function BuildMenuConsole()
{
	ConsoleTextArea = UWindowConsoleTextAreaControl(CreateWindow(class'UWindowConsoleTextAreaControl', 0, 0, WinWidth, WinHeight));
	ConsoleEditControl = UWindowEditControl(CreateControl(class'UWindowEditControl', 0, WinHeight-32, WinWidth, 32));
	ConsoleEditControl.SetFont(F_Normal); // F_Small
	ConsoleEditControl.SetNumericOnly(False);
	ConsoleEditControl.SetMaxLength(400);
	ConsoleEditControl.SetHistory(True);
	
	bMenuConsoleBuilt = true;
}

//==========================================================================================
//	BuildMenuCheats
//
//	Build the cheats tab menu.
//==========================================================================================
function BuildMenuCheats()
{
	CheatsGrid = UDukeCheatsGrid( CreateWindow( class'UDukeCheatsGrid', 10, 60, WinWidth-20, WinHeight-70 ) );

	BuildCheatsTable();

	CheatsGrid.Owner = self;

	bMenuCheatsBuilt = true;
}

//==========================================================================================
//	BuildMenuMaps
//
//	Build the maps tab menu.
//==========================================================================================
function BuildMenuMaps()
{
	MapsGrid = UDukeMapsGrid( CreateWindow( class'UDukeMapsGrid', 10, 60, WinWidth-20, WinHeight-150 ) );

	BuildMapsListTable();

	MapsLoadButton = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	MapsLoadButton.SetText("Load Map");
	MapsLoadButton.SetHelpText("Load the selected map.");

	MapsRefreshButton = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	MapsRefreshButton.SetText("Reload Maps + Search");
	MapsRefreshButton.SetHelpText("Refresh the maps folder with the specified search.");

	MapsSearchPrefixLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	MapsSearchPrefixLabel.SetText( "Search Prefix: " );
	MapsSearchPrefixLabel.SetFont( F_Normal );
	MapsSearchPrefixLabel.Align = TA_Right;

	MapsSearchPrefixEdit = UWindowEditControl( CreateControl(class'UWindowEditControl', 1, 1, 1, 1 ) );
	MapsSearchPrefixEdit.SetHelpText( "Search maps by prefix." );
	MapsSearchPrefixEdit.SetFont( F_Normal );
	MapsSearchPrefixEdit.SetNumericOnly( false );
	MapsSearchPrefixEdit.Align = TA_Right;
	MapsSearchPrefixEdit.SetDelayedNotify( true );    

	MapsGrid.Owner = self;

	bMenuMapsBuilt = true;
}

//==========================================================================================
//	BuildMenuChapters
//
//	Build the chapters tab menu.
//==========================================================================================
function BuildMenuChapters()
{
	ChaptersData = New(None) class'MapLocations';

	ChaptersGrid = UDukeChaptersGrid( CreateWindow( class'UDukeChaptersGrid', 10, 60, WinWidth-20, WinHeight-70 ) );

	BuildChaptersListTable();

	ChaptersGrid.Owner = self;

	bMenuChaptersBuilt = true;
}

//==========================================================================================
//	BuildMenuSpawnList
//
//	Build the spawnlist tab menu.
//==========================================================================================
function BuildMenuSpawnList()
{
	SpawnListGrid = UDukeSpawnListGrid( CreateWindow( class'UDukeSpawnListGrid', 10, 60, WinWidth-20, WinHeight-70 ) );
	SpawnListGrid.Owner = self;

	BuildSpawnListTable();

	bMenuSpawnListBuilt = true;
}

//==========================================================================================
//	ShowMenuConsole
//
//	Show the console tab menu.
//==========================================================================================
function ShowMenuConsole()
{
	HideMenu();
	iCurrentTab = 1;

	if (bMenuConsoleBuilt == false)
		BuildMenuConsole();

	ConsoleTextArea.ShowWindow();
	ConsoleEditControl.ShowWindow();
}

//==========================================================================================
//	ShowMenuCheats
//
//	Show the cheats tab menu.
//==========================================================================================
function ShowMenuCheats()
{
	HideMenu();
	iCurrentTab = 2;

	if (bMenuCheatsBuilt == false)
		BuildMenuCheats();

	CheatsGrid.ShowWindow();
}

//==========================================================================================
//	ShowMenuMaps
//
//	Show the maps tab menu.
//==========================================================================================
function ShowMenuMaps()
{
	HideMenu();
	iCurrentTab = 3;

	if (bMenuMapsBuilt == false)
		BuildMenuMaps();

	MapsGrid.ShowWindow();
	MapsLoadButton.ShowWindow();
	MapsRefreshButton.ShowWindow();
	MapsSearchPrefixLabel.ShowWindow();
	MapsSearchPrefixEdit.ShowWindow();
}

//==========================================================================================
//	ShowMenuChapters
//
//	Show the chapters tab menu.
//==========================================================================================
function ShowMenuChapters()
{
	HideMenu();
	iCurrentTab = 4;

	if (bMenuChaptersBuilt == false)
		BuildMenuChapters();

	ChaptersGrid.ShowWindow();
}

//==========================================================================================
//	ShowMenuSpawnList
//
//	Show the spawnlist tab menu.
//==========================================================================================
function ShowMenuSpawnList()
{
	HideMenu();
	iCurrentTab = 5;

	if (bMenuSpawnListBuilt == false)
		BuildMenuSpawnList();

	SpawnListGrid.ShowWindow();
}

//==========================================================================================
//	HideMenu
//
//	Hide everything in the menu.
//==========================================================================================
function HideMenu()
{
	// console menu
	ConsoleTextArea.HideWindow();
	ConsoleEditControl.HideWindow();
	// cheats menu
	CheatsGrid.HideWindow();
	// maps menu
	MapsGrid.HideWindow();
	MapsLoadButton.HideWindow();
	MapsRefreshButton.HideWindow();
	MapsSearchPrefixLabel.HideWindow();
	MapsSearchPrefixEdit.HideWindow();
	// chapters menu
	ChaptersGrid.HideWindow();
	// spawnlist menu
	SpawnListGrid.HideWindow();
}

//==========================================================================================
//	ConsoleWelcome
//
//	Display a happy little welcome message in the ShadesOS console.
//==========================================================================================
function ConsoleWelcome()
{
	ConsoleTextArea.AddText("Welcome to ShadesOS!");
	ConsoleTextArea.AddText(" ");
	ConsoleTextArea.AddText(" ");
	ConsoleTextArea.AddText(" ");
	//ConsoleTextArea.AddText("ShadesOS Console 2.0 is an extension of the original ShadesOS console with many added features, including:");
	//ConsoleTextArea.AddText(" ");
	//ConsoleTextArea.AddText("- Tabbed interface allowing for easy expansion.");
	//ConsoleTextArea.AddText("- Easy-access commands menu.");
	//ConsoleTextArea.AddText("- Actor summoning menu.");
	//ConsoleTextArea.AddText("- Level select and chapter select.");
	//ConsoleTextArea.AddText(" ");
	//ConsoleTextArea.AddText(" ");
	//ConsoleTextArea.AddText(" ");
}

//==========================================================================================
//	Notify
//
//	Called when the player presses a key.
//==========================================================================================
function Notify(UWindowDialogControl C, byte E)
{
	local int i;
	local string s;
	Super.Notify(C, E);

	// tab buttons
	if (E == DE_Click && C == ButtonConsole) ShowMenuConsole();
	if (E == DE_Click && C == ButtonCheats) ShowMenuCheats();
	if (E == DE_Click && C == ButtonMaps) ShowMenuMaps();
	if (E == DE_Click && C == ButtonChapters) ShowMenuChapters();
	if (E == DE_Click && C == ButtonSpawnList) ShowMenuSpawnList();
	//if (E == DE_Change && C == CheckboxUseAnimations) Root.DukeConsole.bOpenCloseAnimations = CheckboxUseAnimations.bChecked;

	if (iCurrentTab == 1) // console menu
	{
		switch(E)
		{
			case DE_EnterPressed:
				switch(C)
				{
					case ConsoleEditControl:
						if (ConsoleEditControl.GetValue() != "")
						{
							s = ConsoleEditControl.GetValue();
							Root.Console.Message( None, "> "$s, 'Console' );
							ConsoleEditControl.Clear();
							if( !Root.Console.ConsoleCommand( s ) )
								Root.Console.Message( None, Localize("Errors","Exec","Core"), 'Console' );
						}
						break;
				}
				break;
			case DE_WheelUpPressed:
				switch(C)
				{
					case ConsoleEditControl: ConsoleTextArea.VertSB.Scroll(-1);
					break;
				}
				break;
			case DE_WheelDownPressed:
				switch(C)
				{
					case ConsoleEditControl: ConsoleTextArea.VertSB.Scroll(1);
					break;
				}
				break;
		}
	}
	else if (iCurrentTab == 2) // cheats menu
	{
		if (E == DE_EnterPressed && C == None && CheatsGrid.GetSelectedItem() != None) ExecuteCommand();
	}
	else if (iCurrentTab == 3) // maps menu
	{
		if (E == DE_Click && C == MapsLoadButton && MapsGrid.GetSelectedItem() != None) LoadLevel();
		if (E == DE_Click && C == MapsRefreshButton) BuildMapsListTable();
		if (E == DE_EnterPressed && C == MapsSearchPrefixEdit) BuildMapsListTable();
		if (E == DE_EnterPressed && C == None && MapsGrid.GetSelectedItem() != None) LoadLevel();
	}
	else if (iCurrentTab == 4) // chapters menu
	{
		if (E == DE_EnterPressed && C == None && ChaptersGrid.GetSelectedItem() != None) LoadLevel();
	}
	else if (iCurrentTab == 5) // spawnlist menu
	{
		//if (E == DE_EnterPressed && C == None && SpawnListGrid.GetSelectedItem() != None) SpawnActor();
	}
}

//==========================================================================================
//	BuildCheatsTable
//
//	Recursive function to build the cheats table, based on the CheatCommandsData struct.
//==========================================================================================
function BuildCheatsTable()
{
	local int i;
	local UDukeCheatsList CheatItem;

	CheatsGrid.EmptyItems();
	CheatsGrid.SelectRow(0);

	for (i = 0; i < NumCheatCommands; i++)
	{
		CheatItem = CheatsGrid.AddCheatListItem(CheatCommandsData[i].Command, CheatCommandsData[i].Description);
	}

	CheatsGrid.SelectRow(0);
}

//==========================================================================================
//	BuildMapsListTable
//
//	Recursive function to build the maps list table.
//==========================================================================================
function BuildMapsListTable()
{
	local string FirstMap, NextMap, TestMap;
	local int i;
	local UDukeMapsList MapItem;

	MapsGrid.EmptyItems();
	MapsGrid.SelectRow(0);

	FirstMap = GetPlayerOwner().GetMapName(MapsSearchPrefixEdit.GetValue(), "", 0);
	NextMap = FirstMap;

	while ( !( FirstMap ~= TestMap ) )
	{
		if ( Right(NextMap, 4) ~= ".dnf" )
			MapItem = MapsGrid.AddMapListItem( Left(NextMap, Len(NextMap) - 4));
		else
			MapItem = MapsGrid.AddMapListItem(NextMap);

		NextMap = GetPlayerOwner().GetMapName(MapsSearchPrefixEdit.GetValue(), NextMap, 1);
		TestMap = NextMap;
	}

	MapsGrid.SelectRow(0);
}

//==========================================================================================
//	BuildChaptersListTable
//
//	Recursive function to build the chapters list table.
//==========================================================================================
function BuildChaptersListTable()
{
	local int i;
	local UDukeChaptersList ChapterItem;

	ChaptersGrid.EmptyItems();
	ChaptersGrid.SelectRow(0);

	for (i = 0; i < ChaptersData.NumMaps; i++)
	{
		ChapterItem = ChaptersGrid.AddChaptersListItem(ChaptersData.Maps[i].URL, ChaptersData.Maps[i].Location, ChaptersData.Maps[i].Name);
	}

	ChaptersGrid.SelectRow(0);
}

//==========================================================================================
//	BuildSpawnListTable
//
//	Recursive function to build the spawnlist table.
//==========================================================================================
function BuildSpawnListTable()
{
	local int i, GridX, GridY, ItemW, ItemH;

	GridX = 8;
	GridY = 8;
	ItemW = 96;
	ItemH = 96;

	for (i = 0; i < NumSpawnList; i++)
	{
		if (SpawnList[i].ActorClassname == "DIVIDER")
		{
			if (GridY != 8)
				GridY += ItemH + 8;

			GridX = 8;
			SpawnListGrid.AddWindow(SpawnList[i].ActorTitle, SpawnList[i].ActorClassname, GridX, GridY, SpawnListGrid.WinWidth, (ItemH / 2));
			GridY += (ItemH / 2) + 8;
		}
		else
		{
			SpawnListGrid.AddWindow(SpawnList[i].ActorTitle, SpawnList[i].ActorClassname, GridX, GridY, ItemW, ItemH);
			GridX += ItemW + 8;
		}
		
		if (GridX + ItemW >= SpawnListGrid.WinWidth)
		{
			SpawnListGrid.NumRows += 1;
			SpawnListGrid.RowHeight = ItemH + 8;
			GridX = 8;
			GridY += ItemH + 8;
		}
	}
}

//==========================================================================================
//	ExecuteCommand
//
//	Run the command specified in the list.
//==========================================================================================
function ExecuteCommand()
{
	GetPlayerOwner().ConsoleCommand(CheatsGrid.GetSelectedItem().CheatCommand);
}

//==========================================================================================
//	LoadLevel
//
//	Load the level selected in the maps list.
//==========================================================================================
function LoadLevel()
{
	if (iCurrentTab == 3) // maps screen
		GetPlayerOwner().ClientTravel( MapsGrid.GetSelectedItem().MapName $ "?noauto", TRAVEL_Absolute, false );
	else if (iCurrentTab == 4) // chapters screen
		GetPlayerOwner().ClientTravel( ChaptersGrid.GetSelectedItem().MapFileName $ "?noauto", TRAVEL_Absolute, false );
}

//==========================================================================================
//	BeforePaint
//
//	Called before the frame is painted.
//==========================================================================================
function BeforePaint(Canvas C, float X, float Y)
{
	Super.BeforePaint(C, X, Y);

	// tab buttons
	ButtonConsole.AutoSize( C );
	ButtonMaps.AutoSize( C );
	ButtonChapters.AutoSize( C );
	ButtonCheats.AutoSize( C );
	ButtonSpawnList.AutoSize( C );

	ButtonConsole.WinLeft = 10;
	ButtonConsole.WinTop = 10;

	ButtonMaps.WinLeft = ButtonConsole.WinLeft + ButtonConsole.WinWidth + 10;
	ButtonMaps.WinTop = 10;

	ButtonChapters.WinLeft = ButtonMaps.WinLeft + ButtonMaps.WinWidth + 10;
	ButtonChapters.WinTop = 10;

	ButtonCheats.WinLeft = ButtonChapters.WinLeft + ButtonChapters.WinWidth + 10;
	ButtonCheats.WinTop = 10;

	ButtonSpawnList.WinLeft = ButtonCheats.WinLeft + ButtonCheats.WinWidth + 10;
	ButtonSpawnList.WinTop = 10;

	//CheckboxUseAnimations.SetSize( ButtonSpawnList.WinHeight, ButtonSpawnList.WinHeight );
	//CheckboxUseAnimations.WinLeft = WinWidth - CheckboxUseAnimations.WinWidth - 10;
	//CheckboxUseAnimations.WinTop = 10;

	if (iCurrentTab == 1) // console screen
	{
		ConsoleEditControl.SetSize( WinWidth, ConsoleEditControl.WinHeight );
		ConsoleEditControl.WinLeft = 0;
		ConsoleEditControl.WinTop = WinHeight - ConsoleEditControl.WinHeight;
		ConsoleEditControl.EditBoxWidth = WinWidth;

		ConsoleTextArea.SetSize( WinWidth, WinHeight - ConsoleEditControl.WinHeight - 60 );
		ConsoleTextArea.WinTop = 60;
	}
	else if (iCurrentTab == 2) // cheats list screen
	{
		
	}
	else if (iCurrentTab == 3) // maps list screen
	{
		MapsLoadButton.AutoSize( C );
		MapsRefreshButton.AutoSize( C );
		MapsSearchPrefixLabel.AutoSize( C );

		MapsLoadButton.WinLeft = WinWidth - MapsLoadButton.WinWidth - 10;
		MapsLoadButton.WinTop = WinHeight - MapsLoadButton.WinHeight - 10;

		MapsRefreshButton.WinLeft = 10;
		MapsRefreshButton.WinTop = WinHeight - MapsRefreshButton.WinHeight - 10;

		MapsSearchPrefixLabel.WinLeft = 10;
		MapsSearchPrefixLabel.WinTop = WinHeight - (MapsRefreshButton.WinHeight * 2);

		MapsSearchPrefixEdit.SetSize( 300, MapsSearchPrefixEdit.WinHeight );
		MapsSearchPrefixEdit.WinLeft = MapsSearchPrefixLabel.WinWidth + 5;
		MapsSearchPrefixEdit.WinTop = WinHeight - (MapsRefreshButton.WinHeight * 2) - 10;
	}
	else if (iCurrentTab == 4) // chapters list screen
	{

	}
	else if (iCurrentTab == 5) // spawnlist screen
	{

	}
}

//==========================================================================================
//	Paint
//
//	Called when the frame is painted.
//==========================================================================================
function Paint(Canvas C, float MouseX, float MouseY)
{
	Super.Paint(C, MouseX, MouseY);
}

//==========================================================================================
//	AfterPaint
//
//	Called after the frame is painted.
//==========================================================================================
function AfterPaint(Canvas C, float X, float Y)
{
	Super.AfterPaint(C, X, Y);
}

//==========================================================================================
//	DefaultProperties
//
//	Sets the default properties of variables.
//==========================================================================================
DefaultProperties
{
	// always begin console on tab 0
	iCurrentTab = 0;

	// spawnlist
	NumSpawnList = 91;
	SpawnList[0]=(ActorTitle="Weapons",ActorClassname="DIVIDER"); // divider
	SpawnList[1]=(ActorTitle="Chainsaw",ActorClassname="dnGame.DukeChainsaw");
	SpawnList[2]=(ActorTitle="Pistol",ActorClassname="dnGame.Pistol");
	SpawnList[3]=(ActorTitle="Shotgun",ActorClassname="dnGame.Shotgun");
	SpawnList[4]=(ActorTitle="M16",ActorClassname="dnGame.M16");
	SpawnList[5]=(ActorTitle="SniperRifle",ActorClassname="dnGame.SniperRifle");
	SpawnList[6]=(ActorTitle="MultiBomb",ActorClassname="dnGame.MultiBomb");
	SpawnList[7]=(ActorTitle="TripMine",ActorClassname="dnGame.TripMine");
	SpawnList[8]=(ActorTitle="RPG",ActorClassname="dnGame.RPG");
	SpawnList[9]=(ActorTitle="ShrinkRay",ActorClassname="dnGame.ShrinkRay");
	SpawnList[10]=(ActorTitle="Flamethrower",ActorClassname="dnGame.Flamethrower");
	SpawnList[11]=(ActorTitle="Freezer",ActorClassname="dnGame.Freezer");
	SpawnList[12]=(ActorTitle="ZoomMode",ActorClassname="dnGame.Upgrade_ZoomMode");
	SpawnList[13]=(ActorTitle="NightVision",ActorClassname="dnGame.Upgrade_NightVision");
	SpawnList[14]=(ActorTitle="HeatVision",ActorClassname="dnGame.Upgrade_HeatVision");
	SpawnList[15]=(ActorTitle="EMP",ActorClassname="dnGame.Upgrade_EMP");
	SpawnList[16]=(ActorTitle="MedKit",ActorClassname="dnGame.MedKit");
	SpawnList[17]=(ActorTitle="Hypogun",ActorClassname="dnGame.Hypogun");
	SpawnList[18]=(ActorTitle="Rebreather",ActorClassname="dnGame.Rebreather");
	SpawnList[19]=(ActorTitle="RiotShield",ActorClassname="dnGame.RiotShield");
	SpawnList[20]=(ActorTitle="PowerCell",ActorClassname="dnGame.PowerCell");
	SpawnList[21]=(ActorTitle="Jetpack",ActorClassname="dnGame.Jetpack");
	SpawnList[22]=(ActorTitle="Friendlies",ActorClassname="DIVIDER"); // divider
	SpawnList[23]=(ActorTitle="BUDDBot",ActorClassname="dnAI.BUDDBot");
	SpawnList[24]=(ActorTitle="EDF Freezer",ActorClassname="dnAI.EDFFreezer");
	SpawnList[25]=(ActorTitle="Dam Guide",ActorClassname="dnAI.NPCDamGuide");
	SpawnList[26]=(ActorTitle="Female 1",ActorClassname="dnAI.NPCFemale1");
	SpawnList[27]=(ActorTitle="Male 1",ActorClassname="dnAI.NPCMale1");
	SpawnList[28]=(ActorTitle="Male 2",ActorClassname="dnAI.NPCMale2");
	SpawnList[29]=(ActorTitle="Male 3",ActorClassname="dnAI.NPCMale3");
	SpawnList[30]=(ActorTitle="Male 4",ActorClassname="dnAI.NPCMale4");
	SpawnList[31]=(ActorTitle="Mechanic",ActorClassname="dnAI.NPCMechanic1");
	SpawnList[32]=(ActorTitle="Random Human",ActorClassname="dnAI.NPCRandom");
	SpawnList[33]=(ActorTitle="Stripper",ActorClassname="dnAI.NPCStripper");
	SpawnList[34]=(ActorTitle="Earth Defense Force",ActorClassname="DIVIDER"); // divider
	SpawnList[35]=(ActorTitle="Jetski",ActorClassname="dnAI.AIJetski");
	SpawnList[36]=(ActorTitle="Helicopter",ActorClassname="dnAI.EDFCopter");
	SpawnList[37]=(ActorTitle="Dog",ActorClassname="dnAI.EDFDog");
	SpawnList[38]=(ActorTitle="EDF-209",ActorClassname="dnAI.EDFHeavyWeps");
	SpawnList[39]=(ActorTitle="EDF-209 (BIG)",ActorClassname="dnAI.EDFHeavyWepsBig");
	SpawnList[40]=(ActorTitle="Sapper",ActorClassname="dnAI.EDFSapper");
	SpawnList[41]=(ActorTitle="Sapper (Goggles)",ActorClassname="dnAI.EDFSapperGoggles");
	SpawnList[42]=(ActorTitle="Sapper (One Arm)",ActorClassname="dnAI.EDFSapperOneArm");
	SpawnList[43]=(ActorTitle="Sniper",ActorClassname="dnAI.EDFSniper");
	SpawnList[44]=(ActorTitle="Soldier",ActorClassname="dnAI.EDFSoldier");
	SpawnList[45]=(ActorTitle="Desert Soldier",ActorClassname="dnAI.RandomDesert");
	SpawnList[46]=(ActorTitle="Desert Soldier (Shield)",ActorClassname="dnAI.RandomDesertShield");
	SpawnList[47]=(ActorTitle="SWAT Soldier",ActorClassname="dnAI.RandomSWAT");
	SpawnList[48]=(ActorTitle="SWAT Soldier (Shield)",ActorClassname="dnAI.RandomSWATShield");
	SpawnList[49]=(ActorTitle="Urban Soldier",ActorClassname="dnAI.RandomUrban");
	SpawnList[50]=(ActorTitle="Urban Soldier (Shield)",ActorClassname="dnAI.RandomUrbanShield");
	SpawnList[51]=(ActorTitle="Ceiling Turret",ActorClassname="dnAI.TurretCeiling");
	SpawnList[52]=(ActorTitle="Floor Turret",ActorClassname="dnAI.TurretTripod");
	SpawnList[53]=(ActorTitle="Aliens",ActorClassname="DIVIDER"); // divider
	SpawnList[54]=(ActorTitle="Egg Pod",ActorClassname="dnAI.EggPod");
	SpawnList[55]=(ActorTitle="Octabrain",ActorClassname="dnAI.Octabrain");
	SpawnList[56]=(ActorTitle="Pod Protector",ActorClassname="dnAI.PodProtector");
	SpawnList[57]=(ActorTitle="Sand Worm",ActorClassname="dnAI.SandWorm");
	SpawnList[58]=(ActorTitle="Snatcher",ActorClassname="dnAI.Snatcher");
	SpawnList[59]=(ActorTitle="Adult Snatcher",ActorClassname="dnAI.SnatcherAdult");
	SpawnList[60]=(ActorTitle="Miscellaneous",ActorClassname="DIVIDER");
	SpawnList[61]=(ActorTitle="Snatched Human",ActorClassname="dnAI.NPCRandomSnatched");
	SpawnList[62]=(ActorTitle="Snatched Stripper",ActorClassname="dnAI.SnatchedGirl");
	SpawnList[63]=(ActorTitle="Alien Pig",ActorClassname="dnAI.AlienPig");
	SpawnList[64]=(ActorTitle="Lizard Trooper",ActorClassname="dnAI.LizardTrooper");
	SpawnList[65]=(ActorTitle="Pig Cop",ActorClassname="dnAI.PigCop");
	SpawnList[66]=(ActorTitle="Doctor Proton",ActorClassname="dnAI.ProtonMonitor");
	SpawnList[67]=(ActorTitle="Animals",ActorClassname="DIVIDER"); // divider
	SpawnList[68]=(ActorTitle="Bat",ActorClassname="dnAI.Bat");
	SpawnList[69]=(ActorTitle="Birds",ActorClassname="dnAI.Birds");
	SpawnList[70]=(ActorTitle="Blowfish",ActorClassname="dnAI.Blowfish");
	SpawnList[71]=(ActorTitle="Butterfly Swarm",ActorClassname="dnAI.ButterflySwarm");
	SpawnList[72]=(ActorTitle="Coyote",ActorClassname="dnAI.Coyote");
	SpawnList[73]=(ActorTitle="Fish 1",ActorClassname="dnAI.Fish1");
	SpawnList[74]=(ActorTitle="Fish 2",ActorClassname="dnAI.Fish2");
	SpawnList[75]=(ActorTitle="Gilamonster",ActorClassname="dnAI.Gilamonster");
	SpawnList[76]=(ActorTitle="Mule",ActorClassname="dnAI.Mule");
	SpawnList[77]=(ActorTitle="Scorpion",ActorClassname="dnAI.Scorpion");
	SpawnList[78]=(ActorTitle="Shark",ActorClassname="dnAI.Shark");
	SpawnList[79]=(ActorTitle="Snake",ActorClassname="dnAI.Snake");
	SpawnList[80]=(ActorTitle="Turtle",ActorClassname="dnAI.Turtle");
	SpawnList[81]=(ActorTitle="Vulture",ActorClassname="dnAI.Vulture");

	// cheats
	NumCheatCommands = 30;
	CheatCommandsData[0]=(Command="god",Description="Ignore all damage.");
	CheatCommandsData[1]=(Command="amphibious",Description="Underwater breathe time to infinite.");
	CheatCommandsData[2]=(Command="allammo",Description="Give all weapons and full ammo.");
	CheatCommandsData[3]=(Command="fly",Description="Fly around.");
	CheatCommandsData[4]=(Command="ghost",Description="Fly through walls.");
	CheatCommandsData[5]=(Command="playersonly",Description="Stops time for everything except you.");
	CheatCommandsData[6]=(Command="behindview",Description="Toggle thirdperson mode.");
	CheatCommandsData[7]=(Command="debughud",Description="Toggle developer stats HUD.");
	CheatCommandsData[8]=(Command="invisible",Description="Make yourself invisible to enemies.");
	CheatCommandsData[9]=(Command="give DukeChainsaw",Description="Give Chainsaw.");
	CheatCommandsData[10]=(Command="give Pistol",Description="Give Pistol.");
	CheatCommandsData[11]=(Command="give Shotgun",Description="Give Shotgun.");
	CheatCommandsData[12]=(Command="give M16",Description="Give M16.");
	CheatCommandsData[13]=(Command="give SniperRifle",Description="Give Sniper Rifle.");
	CheatCommandsData[14]=(Command="give MultiBomb",Description="Give Multi-Bomb.");
	CheatCommandsData[15]=(Command="give TripMine",Description="Give Trip Mine.");
	CheatCommandsData[16]=(Command="give RPG",Description="Give RPG.");
	CheatCommandsData[17]=(Command="give ShrinkRay",Description="Give Shrinkray.");
	CheatCommandsData[18]=(Command="give Flamethrower",Description="Give Flamethrower.");
	CheatCommandsData[19]=(Command="give Freezer",Description="Give Freeze Cannon.");
	CheatCommandsData[20]=(Command="give Upgrade_ZoomMode",Description="Give Zoom Vision.");
	CheatCommandsData[21]=(Command="give Upgrade_NightVision",Description="Give Night Vision.");
	CheatCommandsData[22]=(Command="give Upgrade_HeatVision",Description="Give Heat Vision.");
	CheatCommandsData[23]=(Command="give Upgrade_EMP",Description="Give Electromagnetic Pulse.");
	CheatCommandsData[24]=(Command="give MedKit",Description="Give Med Kit.");
	CheatCommandsData[25]=(Command="give Hypogun",Description="Give HypoSpray Gun.");
	CheatCommandsData[26]=(Command="give Rebreather",Description="Give Riot Shield.");
	CheatCommandsData[27]=(Command="give RiotShield",Description="Give Multi-Bomb.");
	CheatCommandsData[28]=(Command="give PowerCell",Description="Give SOS Power Cell.");
	CheatCommandsData[29]=(Command="give Jetpack",Description="Give Jetpack.");
}