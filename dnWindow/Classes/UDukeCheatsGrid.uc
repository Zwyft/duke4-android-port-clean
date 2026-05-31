//=============================================================================
// UDukeCheatsGrid
// John Pollard, Jaycie Ewald
//=============================================================================
class UDukeCheatsGrid extends UWindowGrid;

var UWindowGridColumn               CheatCommand, CheatDescription;

var UDukeCheatsList					CheatsList;
var UDukeCheatsList					SelectedItem;
var int								SelectedRow;

var UDukeDialogClientWindow			Owner;

//=============================================================================
//=============================================================================
function Created()
{
	Super.Created();

	RowHeight = 32;

	CheatsList = New class'dnWindow.UDukeCheatsList';
	CheatsList.SetupSentinel(false);
	CheatsList.bSuspendableSort = false;
}

//=============================================================================
//	AfterCreate
//=============================================================================
function AfterCreate()
{
	Super.AfterCreate();

	CreateColumns();
}

//=============================================================================
//=============================================================================
function Close( optional bool bByParent ) 
{
	Super.Close(bByParent);
}

//=============================================================================
//=============================================================================
function CreateColumns()
{
    local float w;

	w = WinWidth - LookAndFeel.SBPosIndicator.W-5;

	CheatCommand = AddColumn( "Command", w*0.4);
	CheatDescription = AddColumn( "Description", w*0.6);
}

//=============================================================================
//=============================================================================
function DrawCell( Canvas C, float X, float Y, UWindowGridColumn Column, UDukeCheatsList Item)
{
	local font OldFont;

	OldFont = C.Font;
	C.Font = font'mainmenufont';
	switch( Column )
	{
		case CheatCommand:
			Column.ClipText( C, 8+X, 8+Y, Item.CheatCommand);
			break;
		case CheatDescription:
			Column.ClipText( C, 12+X, 8+Y, Item.CheatDescription);
			break;
	}
	C.Font = OldFont;
}

//=============================================================================
//	EmptyItems
//=============================================================================
function EmptyItems()
{
	if (CheatsList == None)
		return;
	
	CheatsList.Clear();	

	SelectedItem = None;
	SelectedRow = 0;
}

//=============================================================================
//	AddCheatListItem
//=============================================================================
function UDukeCheatsList AddCheatListItem(string CheatCommand, string CheatDescription)
{
	local UDukeCheatsList Item;

	if (CheatsList == None)
		return None;

	Item = UDukeCheatsList(CheatsList.Append(class'UDukeCheatsList'));

	if (Item == None)
		return None;

	Item.CheatCommand = CheatCommand;
	Item.CheatDescription = CheatDescription;

	return Item;
}

//=============================================================================
// BeforePaint
//=============================================================================
function BeforePaint(Canvas C, float X, float Y)
{
	local float W, H;
	
	CheatCommand.Cursor = Root.NormalCursor;
	CheatCommand.bSizing = false;
	bSizingColumn = false;
	HorizSB.bDisabled = true;

	C.Font = font'mainmenufont';

	Super.BeforePaint(C, X, Y);
}

//=============================================================================
// PaintColumn
//=============================================================================
function PaintColumn( Canvas C, UWindowGridColumn Column, float MouseX, float MouseY ) 
{
	local float				W, H;
	local float             Y;
	local int               Visible, Skipped;
	local int               TopMargin;
	local int               BottomMargin;
	local UDukeCheatsList List, Item;
	
	C.Font = font'mainmenufont';

	if ( CheatsList == None )
		return;

    List = UDukeCheatsList( CheatsList.Next );		// Skip sentinel

	if ( bShowHorizSB )
		BottomMargin = LookAndFeel.SBPosIndicator.W;
	else
		BottomMargin = 0;

	TopMargin = LookAndFeel.Bevel_GetHeaderedTop() + 2;

	Visible = int( ( WinHeight /*- ( TopMargin + BottomMargin )*/ ) / RowHeight );
	
	VertSB.SetRange(0, GetCount(), Visible );
	TopRow = VertSB.Pos;

//	Y = LookAndFeel.Bevel_GetHeaderedTop();
	Skipped = 0;

	for (Item = List; Item != None; Item = UDukeCheatsList(Item.Next))
	{
//		if (Y > WinHeight /*- RowHeight*/ /*- ( TopMargin + BottomMargin )*/)
//			break;

		if (List.bHidden)
			continue;

		if ( Skipped++ < VertSB.Pos)
			continue;

		W = 0;
		
		if ( Item == SelectedItem )
		{
			C.DrawColor = LookAndFeel.GetTextColor( Self );
		}
		else
		{
			C.DrawColor = LookAndFeel.GetTextColor( Self );
			C.DrawColor.R = 3 * (C.DrawColor.R / 4);
			C.DrawColor.G = 3 * (C.DrawColor.G / 4);
			C.DrawColor.B = 3 * (C.DrawColor.B / 4);
		}

		if (Item != SelectedItem || Column == CheatCommand || Column == CheatDescription)
			DrawCell( C, W, Y + TopMargin, Column, Item);
		
		Y = Y + RowHeight;			
	}
}

//=============================================================================
// GetItemFromRow
//=============================================================================
function UDukeCheatsList GetItemFromRow( int Row )
{
	local int i;
	local UDukeCheatsList List;

	if (CheatsList == None)
		return None;

	if (Row < 0 || Row >= GetCount())
		return None;

    List = UDukeCheatsList( CheatsList.Next );		// Skip sentinel

	i = 0;
	
	while ( List != None )
	{
		if ( !List.bHidden )
		{
    		if ( i == Row )
	    		return List;
			i++;
		}
		List = UDukeCheatsList( List.Next );			
	}

	return None;
}

//=============================================================================
// GetRowFromItem
//=============================================================================
function int GetRowFromItem(UDukeCheatsList Item)
{
	local int				i;
	local UDukeCheatsList List;

	if (CheatsList == None)
		return -1;
	
	if (Item == None)
		return -1;

    List = UDukeCheatsList( CheatsList.Next );

	i = 0;
	
	while ( List != None )
	{
		if ( !List.bHidden )
		{
    		if (Item == List)
	    		return i;
			i++;
		}
		List = UDukeCheatsList( List.Next );			
	}

	return -1;
}

//=============================================================================
// SelectRow
//=============================================================================
function SelectRow( int Row )
{
	local UDukeCheatsList	Item;
	
	Item = GetItemFromRow(Row);
	
	if (Item == None)
		return;

	SelectedItem = Item;
	SelectedRow = Row;
	
	VertSB.Show(SelectedRow);
}

//=============================================================================
// SelectItem
//=============================================================================
function SelectItem(UDukeCheatsList Item)
{
	local int		Row;

	Row = GetRowFromItem(Item);

	if (Row == -1)
		return;
	
	SelectedItem = Item;
	SelectedRow = Row;
}

//=============================================================================
// GetSelectedRow
//=============================================================================
function int GetSelectedRow()
{
	return SelectedRow;
}

//=============================================================================
// GetSelectedItem
//=============================================================================
function UDukeCheatsList GetSelectedItem()
{
	return SelectedItem;
}

//=============================================================================
// DoubleClickRow
//=============================================================================
function DoubleClickRow( int Row )
{
	SelectRow(Row);
	if (Owner != None)
		Owner.Notify(None, DE_EnterPressed);
}

//=============================================================================
// DoubleClick
//=============================================================================
function DoubleClick(float X, float Y)
{
	Super.DoubleClick(X, Y);
	DoubleClickRow( GetSelectedRow());
}

//=============================================================================
// MouseLeaveColumn
//=============================================================================
function MouseLeaveColumn( UWindowGridColumn Column )
{
	ToolTip( "" );
}

//=============================================================================
// KeyDown
//=============================================================================
function KeyDown( int Key, float X, float Y ) 
{
	switch( Key )
	{
	case 0x26: // IK_Up
		SelectRow( Clamp( GetSelectedRow() - 1, 0, GetCount() - 1 ) );
		VertSB.Show( GetSelectedRow());
		break;
	case 0x28: // IK_Down
		SelectRow( Clamp( GetSelectedRow() + 1, 0, GetCount() - 1 ) );
		VertSB.Show( GetSelectedRow());
		break;
	case 0x0D: // IK_Enter:
		DoubleClickRow( GetSelectedRow());
		break;
	default:
		Super.KeyDown( Key, X, Y );
		break;
	}
}

//=============================================================================
// GetCount
//=============================================================================
function int GetCount()
{
	if (CheatsList == None)
		return 0;

	return CheatsList.InternalCount;
}

//=============================================================================
// DefaultProperties
//=============================================================================
DefaultProperties
{

}
