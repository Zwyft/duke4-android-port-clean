//=============================================================================
// UDukeSpawnListItem - a grid column
//=============================================================================
class UDukeSpawnListItem extends UWindowWindow;

var UDukeSpawnListItem	PrevItem;
var UDukeSpawnListItem	NextItem;
var int					ItemNum;
var string				ItemLabel;
var string				ItemClassname;
var texture				ItemImage;
var float				ItemImageAlpha;
var float				StartWinTop;
var float				StartWinBottom;

function Created()
{
	Super.Created();
	StartWinTop = WinTop;
	StartWinBottom = WinTop + WinHeight;
}

function LMouseDown(float X, float Y)
{
	Super.LMouseDown(X, Y);

	ItemImageAlpha = 1.0f;

	//if(X > Min(WinWidth - 5, ParentWindow.WinWidth - WinLeft - 5) && Y < LookAndFeel.ColumnHeadingHeight)
	//{
	//	bSizing = True;
	//	UWindowGrid(ParentWindow.ParentWindow).bSizingColumn = True;
	//	Root.CaptureMouse();
	//}
}

function LMouseUp(float X, float Y)
{
	Super.LMouseUp(X, Y);
	
	ItemImageAlpha = 0.75f;

	//UWindowGrid(ParentWindow.ParentWindow).bSizingColumn = False;
}

function MouseMove(float X, float Y)
{
	Cursor = Root.NormalCursor;

	ItemImageAlpha = 0.75f;
}

function BeforePaint(Canvas C, float X, float Y)
{
	Super.BeforePaint(C, X, Y);
	if (WinWidth < 1) WinWidth = 1;
}

function Paint(Canvas C, float MouseX, float MouseY)
{
	local Region R;
	local Texture T;
	local Color FC;

	LookAndFeel.Bevel_DrawSimpleBevel( Self, C, 0, 0, WinWidth, WinHeight );

	if (ItemClassname == "DIVIDER")
	{
		// do nothing.
	}
	else
	{
		DrawStretchedTexture(C, 0, 0, WinWidth, WinHeight, ItemImage, ItemImageAlpha);
	}

	//T = LookAndFeel.Active;
	//FC = LookAndFeel.HeadingActiveTitleColor;

	//DrawUpBevel( C, 0, 0, WinWidth, LookAndFeel.ColumnHeadingHeight, T);

	C.DrawColor = LookAndFeel.GetTextColor( Self );

	if (ItemClassname == "DIVIDER")
	{
		C.Font = Root.Fonts[F_Large];
		ClipText( C, 8, 16, ItemLabel);
	}
	else
	{
		C.Font = Root.Fonts[F_Small];
		ClipText( C, 8, WinHeight - 16, ItemLabel);
	}

	C.DrawColor.r = 255;
	C.DrawColor.g = 255;
	C.DrawColor.b = 255;
}

function Click(float X, float Y)
{
	//Root.Console.Message( None, ItemClassname$"'s WinTop Value is "$WinTop, 'Console' );
	//Root.Console.Message( None, ItemClassname$"'s Parent's WinTop Value is "$ParentWindow.WinTop, 'Console' );

	if (ItemClassname != "DIVIDER")
	{
		LookAndFeel.PlayMenuSound( Self, MS_SubMenuActivate );
		Root.Console.Message( None, "Spawning class "$ItemClassname, 'Console' );
		//Root.Console.Message( None, "WinTop: "$WinTop, 'Console' );
		//Root.Console.Message( None, "WinLeft: "$WinLeft, 'Console' );
		GetPlayerOwner().ConsoleCommand("summon "$ItemClassname);
	}
}

function RMouseDown(float X, float Y)
{
	//local int Row;
	//Super.RMouseDown(X, Y);

	//if(Y > LookAndFeel.ColumnHeadingHeight)
	//{
	//	Row = ((Y - LookAndFeel.ColumnHeadingHeight) / UWindowGrid(ParentWindow.ParentWindow).RowHeight) + UWindowGrid(ParentWindow.ParentWindow).TopRow;
	//	UWindowGrid(ParentWindow.ParentWindow).SelectRow(Row);
	//	UWindowGrid(ParentWindow.ParentWindow).RightClickRowDown(Row, X+WinLeft, Y+WinTop);
	//}
}

function RMouseUp(float X, float Y)
{
	//local int Row;
	//Super.RMouseUp(X, Y);

	//if(Y > LookAndFeel.ColumnHeadingHeight)
	//{
	//	Row = ((Y - LookAndFeel.ColumnHeadingHeight) / UWindowGrid(ParentWindow.ParentWindow).RowHeight) + UWindowGrid(ParentWindow.ParentWindow).TopRow;
	//	UWindowGrid(ParentWindow.ParentWindow).SelectRow(Row);
	//	UWindowGrid(ParentWindow.ParentWindow).RightClickRow(Row, X+WinLeft, Y+WinTop);
	//}
}

function DoubleClick(float X, float Y)
{
	//local int Row;

	//if(Y < LookAndFeel.ColumnHeadingHeight)
	//{
		Click(X, Y);
	//}
	//else if ( bAllowDoubleClick )
	//{
	//	Row = ((Y - LookAndFeel.ColumnHeadingHeight) / UWindowGrid(ParentWindow.ParentWindow).RowHeight) + UWindowGrid(ParentWindow.ParentWindow).TopRow;
	//	UWindowGrid(ParentWindow.ParentWindow).DoubleClickRow(Row);
	//}
}

function MouseLeave()
{
	Super.MouseLeave();
	ItemImageAlpha = 0.5f;
	//UWindowGrid(ParentWindow.ParentWindow).MouseLeaveColumn(Self);
}

DefaultProperties
{
	ItemImageAlpha = 0.5f;
}
