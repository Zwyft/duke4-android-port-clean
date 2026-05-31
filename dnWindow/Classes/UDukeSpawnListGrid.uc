//=============================================================================
// UDukeSpawnListGrid
// John Pollard, Jaycie Ewald
//=============================================================================
class UDukeSpawnListGrid extends UWindowGrid;

var UDukeSpawnListItem				FirstItem;
var UDukeSpawnListItem				LastItem;

var UDukeSpawnListItem				Items[256];

var UDukeDialogClientWindow			Owner;

var int								ArraySize;
var int								ArrayNum;
var int								NumRows;
var int								RowHeight;
var int								ScrollOfs;

//=============================================================================
//=============================================================================
function Created()
{
	Super.Created();

	VertSB.HideWindow();
}

//=============================================================================
//	AfterCreate
//=============================================================================
function AfterCreate()
{
	Super.AfterCreate();
}

//=============================================================================
//=============================================================================
function Close( optional bool bByParent ) 
{
	Super.Close(bByParent);
}

//=============================================================================
// BeforePaint
//=============================================================================
function BeforePaint(Canvas C, float X, float Y)
{
	Super.BeforePaint(C, X, Y);
}

//=============================================================================
// Paint
//=============================================================================
function Paint( Canvas C, float X, float Y ) 
{
	local int i;

	LookAndFeel.Bevel_DrawSimpleBevel( Self, C, 0, 0, WinWidth, WinHeight );
	//VertSB.SetRange(0, NumRows, int(WinHeight / RowHeight));
	//VertSB.Show(3);

	for (i = 0; i < GetCount(); i++)
	{
		// fuck you stupid bastard
		if ((Items[GetCount() - 1].WinTop + (Items[GetCount() - 1].WinHeight * 2)) - ScrollOfs <= WinTop + WinHeight) break;
		else if ((Items[GetCount() - 1].WinTop + (Items[GetCount() - 1].WinHeight * 2)) - ScrollOfs >= Items[GetCount() - 1].StartWinTop + Items[GetCount() - 1].WinHeight * 2 + 16) break;
		else Items[i].WinTop = Items[i].WinTop - ScrollOfs;
	}

	ScrollOfs = 0;

	//Super.Paint(C, X, Y);
}

//=============================================================================
// GetCount
//=============================================================================
function int GetCount()
{
	return ArraySize;
}

//=============================================================================
// AddWindow
//=============================================================================
function UDukeSpawnListItem AddWindow( string ItemLabel, string ItemClassname, float X, float Y, float W, float H )
{
	local UDukeSpawnListItem	NewItem;
	local UDukeSpawnListItem	OldLastItem;
	local texture 				ItemImage;
	local int					TempArrayNum;

	OldLastItem = LastItem;

	Items[ArrayNum] = UDukeSpawnListItem(ClientArea.CreateWindow(class'UDukeSpawnListItem', X, Y, W, H));

	//if ( LastItem == None )
	//{
	//	NewItem = UDukeSpawnListItem(ClientArea.CreateWindow(class'UDukeSpawnListItem', X, Y, W, H));
	//	FirstItem = NewItem;
	//	NewItem.ItemNum = 0;
	//	ArraySize = 0;
	//}
	//else
	//{
	//	NewItem = UDukeSpawnListItem(ClientArea.CreateWindow(class'UDukeSpawnListItem', X, Y, W, H));
	//	LastItem.NextItem = NewItem;
	//	NewItem.ItemNum = LastItem.ItemNum + 1;
	//	ArraySize = LastItem.ItemNum + 1;
	//}

	ItemImage = Texture(DynamicLoadObject("SpawnList."$ItemClassname, class'Texture'));
	if (ItemImage == None) ItemImage = Texture(DynamicLoadObject("SpawnList.Default", class'Texture'));

	//LastItem = NewItem;
	//NewItem.NextItem = None;
	//NewItem.PrevItem = OldLastItem;

	//NewItem.ItemLabel = ItemLabel;	
	//NewItem.ItemClassname = ItemClassname;	
	//NewItem.ItemImage = ItemImage;	

	Items[ArrayNum].ItemLabel = ItemLabel;	
	Items[ArrayNum].ItemClassname = ItemClassname;	
	Items[ArrayNum].ItemImage = ItemImage;	

	TempArrayNum = ArrayNum;
	ArrayNum++;
	ArraySize++;

	return Items[TempArrayNum];
}

//=============================================================================
// KeyDown
//=============================================================================
function KeyDown(int Key, float X, float Y)
{
	switch(Key)
	{
		case 0x26: // IK_Up
		case 0xEC: // IK_MouseWheelUp
			//Root.Console.Message( None, "WinTop: "$WinTop, 'Console' );
			//Root.Console.Message( None, "WinTop2: "$Items[0].WinTop, 'Console' );
			ScrollOfs -= 16;
			break;
		case 0x28: // IK_Down
		case 0xED: // IK_MouseWheelDown
			//Root.Console.Message( None, "WinTop: "$WinTop, 'Console' );
			//Root.Console.Message( None, "WinTop2: "$Items[0].WinTop, 'Console' );
			ScrollOfs += 16;
			break;
		default: Super.KeyDown(Key, X, Y);
	}
}

//=============================================================================
// DefaultProperties
//=============================================================================
DefaultProperties
{
	ScrollOfs = 0;
}