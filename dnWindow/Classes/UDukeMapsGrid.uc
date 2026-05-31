//=============================================================================
// UDukeMapsGrid
// John Pollard, Jaycie Ewald
//=============================================================================
class UDukeMapsGrid extends UWindowGrid;

var UWindowGridColumn               MapName;

var UDukeMapsList					MapsList;
var UDukeMapsList					SelectedItem;
var int								SelectedRow;

var UDukeDialogClientWindow			Owner;

//=============================================================================
//=============================================================================
function Created()
{
	Super.Created();

	RowHeight = 32;

	MapsList = New class'dnWindow.UDukeMapsList';
	MapsList.SetupSentinel(false);
	MapsList.bSuspendableSort = false;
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

	MapName	 = AddColumn( "Map Name", w);
}

//=============================================================================
//=============================================================================
function DrawCell( Canvas C, float X, float Y, UWindowGridColumn Column, UDukeMapsList Item)
{
	local font OldFont;

	OldFont = C.Font;
	C.Font = font'mainmenufont';
	switch( Column )
	{
		case MapName:
			Column.ClipText( C, 8+X, 8+Y, Item.MapName);
			break;
	}
	C.Font = OldFont;
}

//=============================================================================
//	EmptyItems
//=============================================================================
function EmptyItems()
{
	if (MapsList == None)
		return;
	
	MapsList.Clear();	

	SelectedItem = None;
	SelectedRow = 0;
}

//=============================================================================
//	AddMapListItem
//=============================================================================
function UDukeMapsList AddMapListItem(string MapName)
{
	local UDukeMapsList		Item;

	if (MapsList == None) return None;

	Item = UDukeMapsList(MapsList.Append(class'UDukeMapsList'));

	if (Item == None) return None;

	Item.MapName = MapName;

	return Item;
}

//=============================================================================
//	BeforePaint
//=============================================================================
function BeforePaint(Canvas C, float X, float Y)
{
	local float				W, H;
	
	MapName.Cursor = Root.NormalCursor;
	MapName.bSizing = false;
	bSizingColumn = false;
	HorizSB.bDisabled = true;

	C.Font = font'mainmenufont';

	Super.BeforePaint(C, X, Y);
}

//=============================================================================
//=============================================================================
function PaintColumn( Canvas C, UWindowGridColumn Column, float MouseX, float MouseY ) 
{
	local float				W, H;
	local float             Y;
	local int               Visible, Skipped;
	local int               TopMargin;
	local int               BottomMargin;
	local UDukeMapsList List, Item;
	
	C.Font = font'mainmenufont';

	if ( MapsList == None )
		return;

    List = UDukeMapsList( MapsList.Next );		// Skip sentinel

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

	for (Item = List; Item != None; Item = UDukeMapsList(Item.Next))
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

		if (Item != SelectedItem || Column == MapName)
			DrawCell( C, W, Y + TopMargin, Column, Item);
		
		Y = Y + RowHeight;			
	}
}

//=============================================================================
//	GetItemFromRow
//=============================================================================
function UDukeMapsList GetItemFromRow( int Row )
{
	local int i;
	local UDukeMapsList List;

	if (MapsList == None)
		return None;

	if (Row < 0 || Row >= GetCount())
		return None;

    List = UDukeMapsList( MapsList.Next );		// Skip sentinel

	i = 0;
	
	while ( List != None )
	{
		if ( !List.bHidden )
		{
    		if ( i == Row )
	    		return List;
			i++;
		}
		List = UDukeMapsList( List.Next );			
	}

	return None;
}

//=============================================================================
//	GetRowFromItem
//=============================================================================
function int GetRowFromItem(UDukeMapsList Item)
{
	local int				i;
	local UDukeMapsList List;

	if (MapsList == None)
		return -1;
	
	if (Item == None)
		return -1;

    List = UDukeMapsList( MapsList.Next );

	i = 0;
	
	while ( List != None )
	{
		if ( !List.bHidden )
		{
    		if (Item == List)
	    		return i;
			i++;
		}
		List = UDukeMapsList( List.Next );			
	}

	return -1;
}

//=============================================================================
//=============================================================================
function SelectRow( int Row )
{
	local UDukeMapsList	Item;
	
	Item = GetItemFromRow(Row);
	
	if (Item == None)
		return;

	SelectedItem = Item;
	SelectedRow = Row;
	
	VertSB.Show(SelectedRow);
}

//=============================================================================
//	SelectItem
//=============================================================================
function SelectItem(UDukeMapsList Item)
{
	local int		Row;

	Row = GetRowFromItem(Item);

	if (Row == -1)
		return;
	
	SelectedItem = Item;
	SelectedRow = Row;
}

//=============================================================================
//=============================================================================
function int GetSelectedRow()
{
	return SelectedRow;
}

//=============================================================================
//	GetSelectedItem
//=============================================================================
function UDukeMapsList GetSelectedItem()
{
	return SelectedItem;
}

//=============================================================================
//=============================================================================
function DoubleClickRow( int Row )
{
	SelectRow(Row);
	if (Owner != None)
		Owner.Notify(None, DE_EnterPressed);
}

//=============================================================================
//	
//=============================================================================
function DoubleClick(float X, float Y)
{
	Super.DoubleClick(X, Y);
	DoubleClickRow( GetSelectedRow());
}

//=============================================================================
//=============================================================================
function MouseLeaveColumn( UWindowGridColumn Column )
{
	ToolTip( "" );
}

//=============================================================================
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
//	GetCount
//=============================================================================
function int GetCount()
{
	if (MapsList == None)
		return 0;

	return MapsList.InternalCount;
}

//=============================================================================
//=============================================================================
DefaultProperties
{
}
