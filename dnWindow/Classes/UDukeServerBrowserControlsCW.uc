/*-----------------------------------------------------------------------------
	UDukeServerBrowserControls
	Author: Brandon Reinhart, Scott Alden

	A small window of controls that head up the server browser.
-----------------------------------------------------------------------------*/
class UDukeServerBrowserControlsCW extends UDukePageWindow;

var		UDukeJoinMultiCW			JoinGameWindow;
var     UDukeServerBrowserCW        ServerBrowser;

// Refresh
var     UWindowSmallButton          RefreshButton;
var     localized string            RefreshText;
var     localized string            RefreshHelp;

// Local/Internet
var     UWindowSmallButton          LocalButton;
var     localized string            LocalText;
var     localized string            InternetText;
var     localized string            LocalHelp;

// Use Filters
var		UWindowLabelControl			UseFilterLabel;
var     UWindowCheckBox             UseFilterCheck;
var     localized string            UseFilterText;
var     localized string            UseFilterHelp;

// Filters
var		UWindowSmallButton			FiltersButton;
var		localized string			FiltersText;
var		localized string			FiltersHelp;

// Status Label
var     UWindowLabelControl         StatusLabel;

var		bool						bInitialized;

function Created()
{
    // Filter checkbox
	UseFilterLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	UseFilterLabel.SetText(UseFilterText);
	UseFilterLabel.SetFont(F_Normal);
	UseFilterLabel.Align = TA_Right;

    UseFilterCheck = UWindowCheckbox( CreateControl( class'UWindowCheckbox', 1, 1, 1, 1 ) );
	UseFilterCheck.SetHelpText( UseFilterHelp );
	UseFilterCheck.SetFont( F_Normal );
	UseFilterCheck.Align = TA_Right;
    UseFilterCheck.bChecked = true;

    // Filters
	FiltersButton = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	FiltersButton.SetText( FiltersText );
	FiltersButton.SetFont( F_Normal );
	FiltersButton.SetHelpText( FiltersHelp );

    // Local
	LocalButton = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	LocalButton.SetText( InternetText );
	LocalButton.SetFont( F_Small );
	LocalButton.SetHelpText( LocalHelp );

    // Refresh
	RefreshButton = UWindowSmallButton( CreateControl( class'UWindowSmallButton', 1, 1, 1, 1 ) );
	RefreshButton.SetText( RefreshText );
	RefreshButton.SetFont( F_Small );
	RefreshButton.SetHelpText( RefreshHelp );

    StatusLabel = UWindowLabelControl( CreateControl( class'UWindowLabelControl', 1, 1, 1, 1 ) );
	StatusLabel.SetFont( F_Small );

	bInitialized = true;
	ResizeFrames = 3;
}

function BeforePaint( Canvas C, float X, Float Y )
{
	local int CenterWidth;
	local int CColLeft, CColRight;

	Super.BeforePaint(C, X, Y);

	if ( ResizeFrames == 0 )
		return;
	ResizeFrames--;

	CenterWidth = (WinWidth/4)*3;
	CColLeft = (WinWidth / 2) - 7;
	CColRight = (WinWidth / 2) + 7;

	FiltersButton.AutoSize(C);

	UseFilterLabel.AutoSize( C );
	UseFilterCheck.SetSize( 32, UseFilterCheck.WinHeight );

	UseFilterLabel.WinLeft = 10;
	UseFilterCheck.WinLeft = UseFilterLabel.WinLeft + UseFilterLabel.WinWidth + 5;

	UseFilterCheck.WinTop = (FiltersButton.WinHeight - UseFilterCheck.WinHeight)/2;
	UseFilterLabel.WinTop = UseFilterCheck.WinTop + 10;

	FiltersButton.WinTop = 0;
	FiltersButton.WinLeft = UseFilterCheck.WinLeft + UseFilterCheck.WinWidth + 10;

	RefreshButton.AutoSize(C);
	RefreshButton.WinTop = FiltersButton.WinTop + FiltersButton.WinHeight;
	RefreshButton.WinLeft = 10;

	LocalButton.AutoSize(C);
	LocalButton.WinTop = RefreshButton.WinTop;
	LocalButton.WinLeft = RefreshButton.WinLeft + RefreshButton.WinWidth + 5;

	StatusLabel.AutoSize(C);
	StatusLabel.WinLeft = FiltersButton.WinLeft + ( ( FiltersButton.WinWidth / 2 ) + 45 );
	StatusLabel.WinTop = FiltersButton.WinTop + ( ( FiltersButton.WinHeight / 2 ) - 5 );
}

function Notify( UWindowDialogControl C, byte E )
{
	Super.Notify( C, E );
    
	switch( E )
	{
        case DE_Click:
            switch ( C )
            {
            case RefreshButton:
                if ( ServerBrowser != None )
                    ServerBrowser.Refresh();
                break;
            case FiltersButton:
				Root.ShowModal( JoinGameWindow.ServerFilterWindow );
//				JoinGameWindow.ServerFilterWindow.ShowWindow();
                break;
			case LocalButton:
				if ( LocalButton.Text == LocalText )
				{
					JoinGameWindow.ChangeBrowserMode(1);
					LocalButton.SetText( InternetText );
				}
				else
				{
					JoinGameWindow.ChangeBrowserMode(0);
					LocalButton.SetText( LocalText );
				}
				ResizeFrames = 3;
				break;
            }
            break;
        case DE_Change:
            switch ( C )
            {
            case UseFilterCheck:
                FilterChanged();
                break;
            }
    }
}

function FilterChanged()
{
    if ( ServerBrowser != None )
    {
        ServerBrowser.bUseFilter = UseFilterCheck.bChecked;
        ServerBrowser.ApplyFilter();
    }
}

DefaultProperties
{
    RefreshHelp="Refresh the list of servers."
    RefreshText="Refresh"
    UseFilterText="Use Filters:"
    UseFilterHelp="Turn on/off custom filters."
	FiltersText="Filters"
	FiltersHelp="Click to set up your custom server filters."
	LocalText="Local"
	InternetText="Internet"
	LocalHelp="Switch between LAN and Internet search."
}