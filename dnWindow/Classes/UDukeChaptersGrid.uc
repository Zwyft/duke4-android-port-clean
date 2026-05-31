//=============================================================================
// UDukeChaptersGrid
// John Pollard, Jaycie Ewald
//=============================================================================
class UDukeChaptersGrid extends UWindowGrid;

var UWindowGridColumn               MapFileName, ChapterTitle, MapTitle;

var UDukeChaptersList				ChaptersList;
var UDukeChaptersList				SelectedItem;
var int								SelectedRow;

var UDukeDialogClientWindow			Owner;

//=============================================================================
//=============================================================================
function Created()
{
	Super.Created();

	RowHeight = 32;

	ChaptersList = New class'dnWindow.UDukeChaptersList';
	ChaptersList.SetupSentinel(false);
	ChaptersList.bSuspendableSort = false;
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

	MapFileName		= AddColumn( "Filename", w*0.2);
	ChapterTitle	= AddColumn( "Chapter", w*0.4);
	MapTitle		= AddColumn( "Title", w*0.4);
}

//=============================================================================
//=============================================================================
function DrawCell( Canvas C, float X, float Y, UWindowGridColumn Column, UDukeChaptersList Item)
{
	local font OldFont;

	OldFont = C.Font;
	C.Font = font'mainmenufont';
	switch( Column )
	{
		case MapFileName:
			Column.ClipText( C, 8+X, 8+Y, Item.MapFileName);
			break;
		case ChapterTitle:
			Column.ClipText( C, 12+X, 8+Y, Item.ChapterTitle);
			break;
		case MapTitle:
			Column.ClipText( C, 12+X, 8+Y, Item.MapTitle);
			break;
	}
	C.Font = OldFont;
}

//=============================================================================
//	EmptyItems
//=============================================================================
function EmptyItems()
{
	if (ChaptersList == None)
		return;
	
	ChaptersList.Clear();	

	SelectedItem = None;
	SelectedRow = 0;
}

//=============================================================================
//	AddChaptersListItem
//=============================================================================
function UDukeChaptersList AddChaptersListItem(string MapFileName, string ChapterTitle, string MapTitle)
{
	local UDukeChaptersList		Item;

	if (ChaptersList == None) return None;

	Item = UDukeChaptersList(ChaptersList.Append(class'UDukeChaptersList'));

	if (Item == None) return None;

	Item.MapFileName = MapFileName;
	Item.ChapterTitle = ChapterTitle;
	Item.MapTitle = MapTitle;

	return Item;
}

//=============================================================================
//	BeforePaint
//=============================================================================
function BeforePaint(Canvas C, float X, float Y)
{
	local float				W, H;
	
	MapFileName.Cursor = Root.NormalCursor;
	MapFileName.bSizing = false;
	ChapterTitle.Cursor = Root.NormalCursor;
	ChapterTitle.bSizing = false;
	MapTitle.Cursor = Root.NormalCursor;
	MapTitle.bSizing = false;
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
	local UDukeChaptersList List, Item;
	
	C.Font = font'mainmenufont';

	if ( ChaptersList == None )
		return;

    List = UDukeChaptersList( ChaptersList.Next );		// Skip sentinel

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

	for (Item = List; Item != None; Item = UDukeChaptersList(Item.Next))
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

		if (Item != SelectedItem || Column == MapFileName || Column == ChapterTitle || Column == MapTitle)
			DrawCell( C, W, Y + TopMargin, Column, Item);
		
		Y = Y + RowHeight;			
	}
}

//=============================================================================
//	GetItemFromRow
//=============================================================================
function UDukeChaptersList GetItemFromRow( int Row )
{
	local int i;
	local UDukeChaptersList List;

	if (ChaptersList == None)
		return None;

	if (Row < 0 || Row >= GetCount())
		return None;

    List = UDukeChaptersList( ChaptersList.Next );		// Skip sentinel

	i = 0;
	
	while ( List != None )
	{
		if ( !List.bHidden )
		{
    		if ( i == Row )
	    		return List;
			i++;
		}
		List = UDukeChaptersList( List.Next );			
	}

	return None;
}

//=============================================================================
//	GetRowFromItem
//=============================================================================
function int GetRowFromItem(UDukeChaptersList Item)
{
	local int				i;
	local UDukeChaptersList List;

	if (ChaptersList == None)
		return -1;
	
	if (Item == None)
		return -1;

    List = UDukeChaptersList( ChaptersList.Next );

	i = 0;
	
	while ( List != None )
	{
		if ( !List.bHidden )
		{
    		if (Item == List)
	    		return i;
			i++;
		}
		List = UDukeChaptersList( List.Next );			
	}

	return -1;
}

//=============================================================================
//=============================================================================
function SelectRow( int Row )
{
	local UDukeChaptersList	Item;
	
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
function SelectItem(UDukeChaptersList Item)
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
function UDukeChaptersList GetSelectedItem()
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
	if (ChaptersList == None)
		return 0;

	return ChaptersList.InternalCount;
}

//=============================================================================
//=============================================================================
DefaultProperties
{
}
