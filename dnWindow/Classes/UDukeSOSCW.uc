/*-----------------------------------------------------------------------------
	UDukeSOSCW
	Author: Brandon Reinhart
-----------------------------------------------------------------------------*/
class UDukeSOSCW extends UDukePageWindow;

// Theme Combo
var UWindowLabelControl ThemeLabel;
var UWindowComboControl ThemeCombo;
var localized string ThemeText;
var localized string ThemeHelp;

// Background Combo
var UWindowLabelControl BackgroundLabel;
var UWindowComboControl BackgroundCombo;
var localized string BackgroundText;
var localized string BackgroundHelp;

// Mouse Speed
var UWindowLabelControl MouseLabel;
var UWindowHSliderControl MouseSlider;
var localized string MouseText;
var localized string MouseHelp;

// HUD Scale
var UWindowLabelControl ScaleLabel;
var UWindowHSliderControl ScaleSlider;
var localized string ScaleText;
var localized string ScaleHelp;

// Subtitle Scale
var UWindowLabelControl SubScaleLabel;
var UWindowLabelControl SubtitleLabel;
var UWindowLabelControl SubtitleSfxLabel;
var UWindowHSliderControl SubScaleSlider;
var UWindowCheckbox SubtitlesCombo;
var UWindowCheckbox SubtitlesSfxCombo;
var localized string SubScaleText;
var localized string SubScaleHelp;
var localized string SubtitlesText;
var localized string SubtitlesHelp;
var localized string SubtitlesSfxText;
var localized string SubtitlesSfxHelp;

// Window Red
var UWindowLabelControl GUIRedLabel;
var UWindowHSliderControl GUIRedSlider;
var() localized string GUIRedText;
var() localized string GUIRedHelp;

// Window Green
var UWindowLabelControl GUIGreenLabel;
var UWindowHSliderControl GUIGreenSlider;
var() localized string GUIGreenText;
var() localized string GUIGreenHelp;

// Window Bright
var UWindowLabelControl GUIBlueLabel;
var UWindowHSliderControl GUIBlueSlider;
var() localized string GUIBlueText;
var() localized string GUIBlueHelp;

// Text Red
var UWindowLabelControl GUITextRedLabel;
var UWindowHSliderControl GUITextRedSlider;
var() localized string GUITextRedText;
var() localized string GUITextRedHelp;

// Text Green
var UWindowLabelControl GUITextGreenLabel;
var UWindowHSliderControl GUITextGreenSlider;
var() localized string GUITextGreenText;
var() localized string GUITextGreenHelp;

// Text Bright
var UWindowLabelControl GUITextBlueLabel;
var UWindowHSliderControl GUITextBlueSlider;
var() localized string GUITextBlueText;
var() localized string GUITextBlueHelp;

// Icons Red
var UWindowLabelControl IconRedLabel;
var UWindowHSliderControl IconRedSlider;
var() localized string IconRedText;
var() localized string IconRedHelp;

// Icons Green
var UWindowLabelControl IconGreenLabel;
var UWindowHSliderControl IconGreenSlider;
var() localized string IconGreenText;
var() localized string IconGreenHelp;

// Icons Blue
var UWindowLabelControl IconBlueLabel;
var UWindowHSliderControl IconBlueSlider;
var() localized string IconBlueText;
var() localized string IconBlueHelp;

// Translucent Icons
var UWindowLabelControl TranslucentIconLabel;
var UWindowCheckbox TranslucentIconCombo;
var localized string TranslucentIconText;
var localized string TranslucentIconHelp;

// Crosshair Red
var UWindowLabelControl CrosshairRedLabel;
var UWindowHSliderControl CrosshairRedSlider;
var() localized string CrosshairRedText;
var() localized string CrosshairRedHelp;

// Crosshair Green
var UWindowLabelControl CrosshairGreenLabel;
var UWindowHSliderControl CrosshairGreenSlider;
var() localized string CrosshairGreenText;
var() localized string CrosshairGreenHelp;

// Crosshair Blue
var UWindowLabelControl CrosshairBlueLabel;
var UWindowHSliderControl CrosshairBlueSlider;
var() localized string CrosshairBlueText;
var() localized string CrosshairBlueHelp;

// Crosshair Scale
var UWindowLabelControl CrosshairScaleLabel;
var UWindowHSliderControl CrosshairScaleSlider;
var() localized string CrosshairScaleText;
var() localized string CrosshairScaleHelp;

var bool bInitialized;
var float ControlOffset;

function Created()
{
	local string ThingName, ThingDesc, ExtraData;

	Super.Created();

	// Theme
	ThemeLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	ThemeLabel.SetText( ThemeText );
	ThemeLabel.SetFont( F_Normal );
	ThemeLabel.Align = TA_Right;

	ThemeCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', 1, 1, 1, 1));
	ThemeCombo.SetHelpText( ThemeHelp );
	ThemeCombo.SetFont( F_Normal );
	ThemeCombo.SetEditable( false );
	ThemeCombo.Align = TA_Right;

	// Background
	BackgroundLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	BackgroundLabel.SetText( BackgroundText );
	BackgroundLabel.SetFont( F_Normal );
	BackgroundLabel.Align = TA_Right;

	BackgroundCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', 1, 1, 1, 1));
	BackgroundCombo.SetHelpText( BackgroundHelp );
	BackgroundCombo.SetFont( F_Normal );
	BackgroundCombo.SetEditable( false );
	BackgroundCombo.Align = TA_Right;

	// Mouse speed
	MouseLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	MouseLabel.SetText(MouseText);
	MouseLabel.SetFont(F_Normal);
	MouseLabel.Align = TA_Right;

	MouseSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', 1, 1, 1, 1));
	MouseSlider.bNoSlidingNotify = True;
	MouseSlider.SetRange(40, 500, 5);
	MouseSlider.SetHelpText(MouseHelp);
	MouseSlider.SetFont(F_Normal);
	MouseSlider.Align = TA_Right;

	// HUD Scale
	ScaleLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	ScaleLabel.SetText(ScaleText);
	ScaleLabel.SetFont(F_Normal);
	ScaleLabel.Align = TA_Right;

	ScaleSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', 1, 1, 1, 1));
	ScaleSlider.bNoSlidingNotify = True;
	ScaleSlider.SetRange(1, 14, 1);
	ScaleSlider.SetHelpText(ScaleHelp);
	ScaleSlider.SetFont(F_Normal);
	ScaleSlider.Align = TA_Right;
	
	SubtitleLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	SubtitleLabel.SetText(SubtitlesText);
	SubtitleLabel.SetFont(F_Normal);
	SubtitleLabel.Align = TA_Right;
	
	SubtitlesCombo = UWindowCheckbox(CreateControl(class'UWindowCheckbox', 1, 1, 1, 1));

	SubtitlesCombo.bChecked = bool(GetPlayerOwner().ConsoleCommand("GET DukeHUD bSubtitles"));
	SubtitlesCombo.SetHelpText(SubtitlesHelp);
	SubtitlesCombo.SetFont(F_Normal);
	SubtitlesCombo.Align = TA_Right;

	SubtitleSfxLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	SubtitleSfxLabel.SetText(SubtitlesSfxText);
	SubtitleSfxLabel.SetFont(F_Normal);
	SubtitleSfxLabel.Align = TA_Right;

	SubtitlesSfxCombo = UWindowCheckbox(CreateControl(class'UWindowCheckbox', 1, 1, 1, 1));

	SubtitlesSfxCombo.bChecked = bool(GetPlayerOwner().ConsoleCommand("GET DukeHUD bSubtitlesSfx"));
	SubtitlesSfxCombo.SetHelpText(SubtitlesSfxHelp);
	SubtitlesSfxCombo.SetFont(F_Normal);
	SubtitlesSfxCombo.Align = TA_Right;

	// Subtitle Scale
	SubScaleLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	SubScaleLabel.SetText(SubScaleText);
	SubScaleLabel.SetFont(F_Normal);
	SubScaleLabel.Align = TA_Right;

	SubScaleSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', 1, 1, 1, 1));
	SubScaleSlider.bNoSlidingNotify = True;
	SubScaleSlider.SetRange(1, 5, 1);
	SubScaleSlider.SetHelpText(SubScaleHelp);
	SubScaleSlider.SetFont(F_Normal);
	SubScaleSlider.Align = TA_Right;

	// Translucent Icons

	TranslucentIconLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	TranslucentIconLabel.SetText(TranslucentIconText);
	TranslucentIconLabel.SetFont(F_Normal);
	TranslucentIconLabel.Align = TA_Right;

	TranslucentIconCombo = UWindowCheckbox(CreateControl(class'UWindowCheckbox', 1, 1, 1, 1));

	TranslucentIconCombo.bChecked = UDukeRootWindow(Root).Desktop.ThemeTranslucentIcons;
	TranslucentIconCombo.SetHelpText(TranslucentIconHelp);
	TranslucentIconCombo.SetFont(F_Normal);
	TranslucentIconCombo.Align = TA_Right;

	CreateGUISliders();
	LoadAvailableSettings();

	ResizeFrames = 4;
}

function LoadAvailableSettings()
{
	local string TestName, ThingName, ThingDesc, ExtraData, Package;
	local int i, Index;

	TestName = "";
	i = 0;
	while ( true )
	{
		GetPlayerOwner().GetNextThing( "Theme", "Theme", ThingName, 1, ThingName, ThingDesc, ExtraData );
		if ( ThingName == TestName )
			break;
		if ( TestName == "" )
			TestName = ThingName;

		ThemeCombo.AddItem( ThingDesc, ThingName$"|"$ExtraData );
		if ( UDukeRootWindow(Root).Desktop.ThemePackage == ThingName )
			Index = i;
		i++;
	}
	ThemeCombo.SetSelectedIndex( Index );

	TestName = "";
	i = 0;
	while ( true )
	{
		GetPlayerOwner().GetNextThing( "Background", "Background", ThingName, 1, ThingName, ThingDesc, ExtraData );
		if ( ThingName == TestName )
			break;
		if ( TestName == "" )
			TestName = ThingName;

		BackgroundCombo.AddItem( ThingDesc, ThingName$"|"$ExtraData );
		if ( UDukeRootWindow(Root).Desktop.BackgroundName == ThingName )
			Index = i;
		i++;
	}
	BackgroundCombo.SetSelectedIndex( Index );

	MouseSlider.SetValue( Root.Console.MouseScale * 100 );

	ScaleSlider.SetValue(((class'DukeHUD'.default.HUDScale - 1.0) / 0.5) * 8);

	SubScaleSlider.SetValue(((class'DukeHUD'.default.SubScale - 1.0) / 0.5) * 10);

	SubtitlesCombo.bChecked = class'DukeHUD'.default.bSubtitles;

	CrosshairScaleSlider.SetValue(class'DukeHUD'.default.CrosshairScale);
	
	bInitialized = true;
}

function CreateGUISliders()
{
	// GUI Red
	GUIRedLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	GUIRedLabel.SetText(GUIRedText);
	GUIRedLabel.SetFont(F_Normal);
	GUIRedLabel.Align = TA_Right;

	GUIRedSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	GUIRedSlider.SetRange(25, 255, 1);
	GUIRedSlider.SetHelpText(GUIRedHelp);
	GUIRedSlider.SetFont(F_Normal);
	GUIRedSlider.Align = TA_Right;

	// GUI Green
	GUIGreenLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	GUIGreenLabel.SetText(GUIGreenText);
	GUIGreenLabel.SetFont(F_Normal);
	GUIGreenLabel.Align = TA_Right;

	GUIGreenSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', 1, 1, 1, 1 ));
	GUIGreenSlider.SetRange(25, 255, 1);
	GUIGreenSlider.SetHelpText(GUIGreenHelp);
	GUIGreenSlider.SetFont(F_Normal);
	GUIGreenSlider.Align = TA_Right;

	// GUI Blue
	GUIBlueLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	GUIBlueLabel.SetText(GUIBlueText);
	GUIBlueLabel.SetFont(F_Normal);
	GUIBlueLabel.Align = TA_Right;

	GUIBlueSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', 1, 1, 1, 1 ));
	GUIBlueSlider.SetRange(25, 255, 1);
	GUIBlueSlider.SetHelpText(GUIBlueHelp);
	GUIBlueSlider.SetFont(F_Normal);
	GUIBlueSlider.Align = TA_Right;
	
	// GUI Text Red
	GUITextRedLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	GUITextRedLabel.SetText(GUITextRedText);
	GUITextRedLabel.SetFont(F_Normal);
	GUITextRedLabel.Align = TA_Right;

	GUITextRedSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	GUITextRedSlider.SetRange(25, 255, 1);
	GUITextRedSlider.SetHelpText(GUITextRedHelp);
	GUITextRedSlider.SetFont(F_Normal);
	GUITextRedSlider.Align = TA_Right;
	
	// GUI Text Green
	GUITextGreenLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	GUITextGreenLabel.SetText(GUITextGreenText);
	GUITextGreenLabel.SetFont(F_Normal);
	GUITextGreenLabel.Align = TA_Right;

	GUITextGreenSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	GUITextGreenSlider.SetRange(25, 255, 1);
	GUITextGreenSlider.SetHelpText(GUITextGreenHelp);
	GUITextGreenSlider.SetFont(F_Normal);
	GUITextGreenSlider.Align = TA_Right;

	// GUI Text Blue
	GUITextBlueLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	GUITextBlueLabel.SetText(GUITextBlueText);
	GUITextBlueLabel.SetFont(F_Normal);
	GUITextBlueLabel.Align = TA_Right;

	GUITextBlueSlider = UWindowHSliderControl(CreateControl(class'UWindowHSliderControl', 1, 1, 1, 1 ));
	GUITextBlueSlider.SetRange(25, 255, 1);
	GUITextBlueSlider.SetHelpText(GUITextBlueHelp);
	GUITextBlueSlider.SetFont(F_Normal);
	GUITextBlueSlider.Align = TA_Right;
	
	// Icon Color Red
	IconRedLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	IconRedLabel.SetText(IconRedText);
	IconRedLabel.SetFont(F_Normal);
	IconRedLabel.Align = TA_Right;

	IconRedSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	IconRedSlider.SetRange(25, 255, 1);
	IconRedSlider.SetHelpText(IconRedHelp);
	IconRedSlider.SetFont(F_Normal);
	IconRedSlider.Align = TA_Right;

	// Icon Color Green
	IconGreenLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	IconGreenLabel.SetText(IconGreenText);
	IconGreenLabel.SetFont(F_Normal);
	IconGreenLabel.Align = TA_Right;
	
	IconGreenSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	IconGreenSlider.SetRange(25, 255, 1);
	IconGreenSlider.SetHelpText(IconGreenHelp);
	IconGreenSlider.SetFont(F_Normal);
	IconGreenSlider.Align = TA_Right;

	// Icon Color Blue
	IconBlueLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	IconBlueLabel.SetText(IconBlueText);
	IconBlueLabel.SetFont(F_Normal);
	IconBlueLabel.Align = TA_Right;

	IconBlueSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	IconBlueSlider.SetRange(25, 255, 1);
	IconBlueSlider.SetHelpText(IconBlueHelp);
	IconBlueSlider.SetFont(F_Normal);
	IconBlueSlider.Align = TA_Right;	

	// Crosshair Color Red
	CrosshairRedLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	CrosshairRedLabel.SetText(CrosshairRedText);
	CrosshairRedLabel.SetFont(F_Normal);
	CrosshairRedLabel.Align = TA_Right;

	CrosshairRedSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	CrosshairRedSlider.SetRange(25, 255, 1);
	CrosshairRedSlider.SetHelpText(CrosshairRedHelp);
	CrosshairRedSlider.SetFont(F_Normal);
	CrosshairRedSlider.Align = TA_Right;

	// Crosshair Color Green
	CrosshairGreenLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	CrosshairGreenLabel.SetText(CrosshairGreenText);
	CrosshairGreenLabel.SetFont(F_Normal);
	CrosshairGreenLabel.Align = TA_Right;
	
	CrosshairGreenSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	CrosshairGreenSlider.SetRange(25, 255, 1);
	CrosshairGreenSlider.SetHelpText(CrosshairGreenHelp);
	CrosshairGreenSlider.SetFont(F_Normal);
	CrosshairGreenSlider.Align = TA_Right;

	// Crosshair Color Blue
	CrosshairBlueLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	CrosshairBlueLabel.SetText(CrosshairBlueText);
	CrosshairBlueLabel.SetFont(F_Normal);
	CrosshairBlueLabel.Align = TA_Right;

	CrosshairBlueSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	CrosshairBlueSlider.SetRange(25, 255, 1);
	CrosshairBlueSlider.SetHelpText(CrosshairBlueHelp);
	CrosshairBlueSlider.SetFont(F_Normal);
	CrosshairBlueSlider.Align = TA_Right;	

	// Crosshair Scale
	CrosshairScaleLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	CrosshairScaleLabel.SetText(CrosshairScaleText);
	CrosshairScaleLabel.SetFont(F_Normal);
	CrosshairScaleLabel.Align = TA_Right;

	CrosshairScaleSlider = UWindowHSliderControl(CreateControl(	class'UWindowHSliderControl', 1, 1, 1, 1 ));
	CrosshairScaleSlider.SetRange(1, 10, 1);
	CrosshairScaleSlider.SetHelpText(CrosshairScaleHelp);
	CrosshairScaleSlider.SetFont(F_Normal);
	CrosshairScaleSlider.Align = TA_Right;	

	ResetGUISliderValues( false );
}

function BeforePaint( Canvas C, float X, float Y )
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

	// Theme
	ThemeCombo.SetSize( 200, ThemeCombo.WinHeight );
	ThemeCombo.WinLeft = CColRight;
	ThemeCombo.WinTop = ControlOffset;

	ThemeLabel.AutoSize( C );
	ThemeLabel.WinLeft = CColLeft - ThemeLabel.WinWidth;
	ThemeLabel.WinTop = ThemeCombo.WinTop + 8;

	// Background
	BackgroundCombo.SetSize( 200, BackgroundCombo.WinHeight );
	BackgroundCombo.WinLeft = CColRight;
	BackgroundCombo.WinTop = ThemeCombo.WinTop + ThemeCombo.WinHeight + ControlOffset;

	BackgroundLabel.AutoSize( C );
	BackgroundLabel.WinLeft = CColLeft - BackgroundLabel.WinWidth;
	BackgroundLabel.WinTop = BackgroundCombo.WinTop + 8;

	// Mouse speed
	MouseSlider.SetSize( CenterWidth, MouseSlider.WinHeight );
	MouseSlider.SliderWidth = 150;
	MouseSlider.WinLeft = CColRight;
	MouseSlider.WinTop = BackgroundCombo.WinTop + BackgroundCombo.WinHeight + ControlOffset;

	MouseLabel.AutoSize( C );
	MouseLabel.WinLeft = CColLeft - MouseLabel.WinWidth;
	MouseLabel.WinTop = MouseSlider.WinTop + 4;

	// HUD Scale
	ScaleSlider.SetSize(CenterWidth, ScaleSlider.WinHeight);
	ScaleSlider.SliderWidth = 150;
	ScaleSlider.WinLeft = CColRight;
	ScaleSlider.WinTop = MouseSlider.WinTop + MouseSlider.WinHeight + ControlOffset;

	ScaleLabel.AutoSize(C);
	ScaleLabel.WinLeft = CColLeft - ScaleLabel.WinWidth;
	ScaleLabel.WinTop = ScaleSlider.WinTop + 4;

	// Subtitle Scale
	SubScaleSlider.SetSize(CenterWidth, SubScaleSlider.WinHeight + ControlOffset);
	SubScaleSlider.SliderWidth = 150;
	SubScaleSlider.WinLeft = CColRight;
	SubScaleSlider.WinTop = ScaleSlider.WinTop + ScaleSlider.WinHeight + ControlOffset;

	SubScaleLabel.AutoSize(C);
	SubScaleLabel.WinLeft = CColLeft - SubScaleLabel.WinWidth;
	SubScaleLabel.WinTop = SubScaleSlider.WinTop + 4;

	// Subtitles
	SubtitlesCombo.SetSize(CenterWidth, SubtitlesCombo.WinHeight + ControlOffset);
	SubtitlesCombo.WinLeft = CColRight;
	SubtitlesCombo.WinTop = SubScaleLabel.WinTop + SubScaleLabel.WinHeight + ControlOffset + 4;

	SubtitleLabel.AutoSize(C);
	SubtitleLabel.WinLeft = CColLeft - SubtitleLabel.WinWidth;
	SubtitleLabel.WinTop = SubtitlesCombo.WinTop + 10;

	// Subtitles SFX
	SubtitlesSfxCombo.SetSize(CenterWidth, SubtitlesCombo.WinHeight + ControlOffset);
	SubtitlesSfxCombo.WinLeft = CColRight;
	SubtitlesSfxCombo.WinTop = SubtitlesCombo.WinTop + SubtitlesCombo.WinHeight;

	SubtitleSfxLabel.AutoSize(C);
	SubtitleSfxLabel.WinLeft = CColLeft - SubtitleSfxLabel.WinWidth;
	SubtitleSfxLabel.WinTop = SubtitlesSfxCombo.WinTop + 10;

	// for whatever reason the window height still doesnt adjust, and the bottom is slightly cut off -x

	// GUI Red
	GUIRedSlider.SetSize( CenterWidth, GUIRedSlider.WinHeight );
	GUIRedSlider.SliderWidth = 150;
	GUIRedSlider.WinLeft = CColRight;
	GUIRedSlider.WinTop = SubtitlesSfxCombo.WinTop + SubtitlesSfxCombo.WinHeight + ControlOffSet;

	GUIRedLabel.AutoSize( C );
	GUIRedLabel.WinLeft = CColLeft - GUIRedLabel.WinWidth;
	GUIRedLabel.WinTop = GUIRedSlider.WinTop + 4;

	// GUI Green
	GUIGreenSlider.SetSize( CenterWidth, GUIGreenSlider.WinHeight );
	GUIGreenSlider.SliderWidth = 150;
	GUIGreenSlider.WinLeft = CColRight;
	GUIGreenSlider.WinTop = GUIRedSlider.WinTop + GUIRedSlider.WinHeight + ControlOffset/4;

	GUIGreenLabel.AutoSize( C );
	GUIGreenLabel.WinLeft = CColLeft - GUIGreenLabel.WinWidth;
	GUIGreenLabel.WinTop = GUIGreenSlider.WinTop + 4;

	// GUI Blue
	GUIBlueSlider.SetSize( CenterWidth, GUIBlueSlider.WinHeight );
	GUIBlueSlider.SliderWidth = 150;
	GUIBlueSlider.WinLeft = CColRight;
	GUIBlueSlider.WinTop = GUIGreenSlider.WinTop + GUIGreenSlider.WinHeight + ControlOffset/4;

	GUIBlueLabel.AutoSize( C );
	GUIBlueLabel.WinLeft = CColLeft - GUIBlueLabel.WinWidth;
	GUIBlueLabel.WinTop = GUIBlueSlider.WinTop + 4;

	// GUI Text Red
	GUITextRedSlider.SetSize( CenterWidth, GUITextRedSlider.WinHeight );
	GUITextRedSlider.SliderWidth = 150;
	GUITextRedSlider.WinLeft = CColRight;
	GUITextRedSlider.WinTop = GUIBlueSlider.WinTop + GUIBlueSlider.WinHeight + ControlOffset;

	GUITextRedLabel.AutoSize( C );
	GUITextRedLabel.WinLeft = CColLeft - GUITextRedLabel.WinWidth;
	GUITextRedLabel.WinTop = GUITextRedSlider.WinTop + 4;

	// GUI Text Green
	GUITextGreenSlider.SetSize( CenterWidth, GUITextGreenSlider.WinHeight + ControlOffset );
	GUITextGreenSlider.SliderWidth = 150;
	GUITextGreenSlider.WinLeft = CColRight;
	GUITextGreenSlider.WinTop = GUITextRedSlider.WinTop + GUITextRedSlider.WinHeight + ControlOffset;

	GUITextGreenLabel.AutoSize( C );
	GUITextGreenLabel.WinLeft = CColLeft - GUITextGreenLabel.WinWidth;
	GUITextGreenLabel.WinTop = GUITextGreenSlider.WinTop + 4;

	// GUI Text Blue
	GUITextBlueSlider.SetSize( CenterWidth, GUITextBlueSlider.WinHeight + ControlOffset);
	GUITextBlueSlider.SliderWidth = 150;
	GUITextBlueSlider.WinLeft = CColRight;
	GUITextBlueSlider.WinTop = GUITextGreenSlider.WinTop + GUITextGreenSlider.WinHeight + ControlOffset/4;

	GUITextBlueLabel.AutoSize( C );
	GUITextBlueLabel.WinLeft = CColLeft - GUITextBlueLabel.WinWidth;
	GUITextBlueLabel.WinTop = GUITextBlueSlider.WinTop + 4;

	// Icon Red Color
	IconRedSlider.SetSize( CenterWidth, IconRedSlider.WinHeight + ControlOffset);
	IconRedSlider.SliderWidth = 150;
	IconRedSlider.WinLeft = CColRight;
	IconRedSlider.WinTop = GUITextBlueSlider.WinTop + GUITextBlueSlider.WinHeight + ControlOffset/4 + 15;

	IconRedLabel.AutoSize( C );
	IconRedLabel.WinLeft = CColLeft - IconRedLabel.WinWidth;
	IconRedLabel.WinTop = IconRedSlider.WinTop + 4;

	// Icon Green Color
	IconGreenSlider.SetSize( CenterWidth, IconGreenSlider.WinHeight + ControlOffset);
	IconGreenSlider.SliderWidth = 150;
	IconGreenSlider.WinLeft = CColRight;
	IconGreenSlider.WinTop = IconRedSlider.WinTop + IconRedSlider.WinHeight + ControlOffset/4;

	IconGreenLabel.AutoSize( C );
	IconGreenLabel.WinLeft = CColLeft - IconGreenLabel.WinWidth;
	IconGreenLabel.WinTop = IconGreenSlider.WinTop + 4;

	// Icon Blue Color
	IconBlueSlider.SetSize( CenterWidth, IconBlueSlider.WinHeight + ControlOffset);
	IconBlueSlider.SliderWidth = 150;
	IconBlueSlider.WinLeft = CColRight;
	IconBlueSlider.WinTop = IconGreenSlider.WinTop + IconGreenSlider.WinHeight + ControlOffset/4;

	IconBlueLabel.AutoSize( C );
	IconBlueLabel.WinLeft = CColLeft - IconBlueLabel.WinWidth;
	IconBlueLabel.WinTop = IconBlueSlider.WinTop + 4;

	// Translucent Icons
	TranslucentIconCombo.SetSize(CenterWidth, IconBlueSlider.WinHeight + ControlOffset + 4);
	TranslucentIconCombo.WinLeft = CColRight;
	TranslucentIconCombo.WinTop = IconBlueSlider.WinTop + IconBlueSlider.WinHeight + ControlOffset;

	TranslucentIconLabel.AutoSize(C);
	TranslucentIconLabel.WinLeft = CColLeft - TranslucentIconLabel.WinWidth;
	TranslucentIconLabel.WinTop = TranslucentIconCombo.WinTop + 10;

	////////////////////////

	// Crosshair Red Color
	CrosshairRedSlider.SetSize( CenterWidth, CrosshairRedSlider.WinHeight + ControlOffset);
	CrosshairRedSlider.SliderWidth = 150;
	CrosshairRedSlider.WinLeft = CColRight;
	CrosshairRedSlider.Wintop = TranslucentIconCombo.WinTop + TranslucentIconCombo.WinHeight + ControlOffset/4 + texture'hud_effects.ingame_hud.dmg_radiation'.VSize + texture'BlackTexture'.VSize + 15;
	
	CrosshairRedLabel.AutoSize( C );
	CrosshairRedLabel.WinLeft = CColLeft - CrosshairRedLabel.WinWidth;
	CrosshairRedLabel.WinTop = CrosshairRedSlider.WinTop + 4;

	// Crosshair Green Color
	CrosshairGreenSlider.SetSize( CenterWidth, CrosshairGreenSlider.WinHeight + ControlOffset);
	CrosshairGreenSlider.SliderWidth = 150;
	CrosshairGreenSlider.WinLeft = CColRight;
	CrosshairGreenSlider.WinTop = CrosshairRedSlider.WinTop + CrosshairRedSlider.WinHeight + ControlOffset/4;

	CrosshairGreenLabel.AutoSize( C );
	CrosshairGreenLabel.WinLeft = CColLeft - CrosshairGreenLabel.WinWidth;
	CrosshairGreenLabel.WinTop = CrosshairGreenSlider.WinTop + 4;

	// Crosshair Blue Color
	CrosshairBlueSlider.SetSize( CenterWidth, CrosshairBlueSlider.WinHeight + ControlOffset);
	CrosshairBlueSlider.SliderWidth = 150;
	CrosshairBlueSlider.WinLeft = CColRight;
	CrosshairBlueSlider.WinTop = CrosshairGreenSlider.WinTop + CrosshairGreenSlider.WinHeight + ControlOffset/4;

	CrosshairBlueLabel.AutoSize( C );
	CrosshairBlueLabel.WinLeft = CColLeft - CrosshairBlueLabel.WinWidth;
	CrosshairBlueLabel.WinTop = CrosshairBlueSlider.WinTop + 4;

	// Crosshair Scale Color
	CrosshairScaleSlider.SetSize( CenterWidth, CrosshairScaleSlider.WinHeight + ControlOffset);
	CrosshairScaleSlider.SliderWidth = 150;
	CrosshairScaleSlider.WinLeft = CColRight;
	CrosshairScaleSlider.WinTop = CrosshairBlueSlider.WinTop + CrosshairBlueSlider.WinHeight + ControlOffset/4;

	CrosshairScaleLabel.AutoSize( C );
	CrosshairScaleLabel.WinLeft = CColLeft - CrosshairScaleLabel.WinWidth;
	CrosshairScaleLabel.WinTop = CrosshairScaleSlider.WinTop + 4;

	DesiredWidth = 220;
	DesiredHeight = CrosshairScaleSlider.WinTop + CrosshairScaleSlider.WinHeight + ControlOffset + 15;
}

function Paint( Canvas C, float X, float Y )
{
	local byte OldStyle;
	local color OldDrawColor;
	local float XL, YL, XPos, YPos;
	local int i, j;
	local Texture T;

	Super.Paint( C, X, Y );

	j = 0;
	T = texture'hud_effects.ingame_hud.dmg_radiation';

	XPos = T.USize;
	YPos = TranslucentIconCombo.WinTop + TranslucentIconCombo.WinHeight + ControlOffset + 15;
	//YPos = CrosshairBlueSlider.WinTop + CrosshairBlueSlider.WinHeight + ControlOffset + 15;

	LookAndFeel.Bevel_DrawSimpleBevel( Self, C, XPos, YPos, T.USize*2, T.VSize );
	LookAndFeel.Bevel_DrawSimpleBevel( Self, C, XPos+T.USize*3, YPos, T.USize*2, T.VSize );

	OldStyle = C.Style;
	OldDrawColor = C.DrawColor;

	C.Style = GetPlayerOwner().ERenderStyle.STY_Normal;
	C.DrawColor = class'DukeHUD'.default.HUDColor;
	DrawStretchedTextureSegment( C, XPos, YPos,	T.USize*2, T.VSize, 0, 0, 1, 1, texture'BlackTexture', 1.0 );

	C.Style = GetPlayerOwner().ERenderStyle.STY_Normal;
	C.DrawColor = class'DukeHUD'.default.HUDColor;
	DrawStretchedTextureSegment( C, XPos+T.USize*3, YPos, T.USize*2, T.VSize, 0, 0, 1, 1, texture'BlackTexture', 1.0 );

	C.Style = GetPlayerOwner().ERenderStyle.STY_Translucent;
	C.DrawColor = class'DukeHUD'.default.HUDColor;
	DrawStretchedTextureSegment( C, XPos, YPos,	T.USize, T.VSize, 0, 0, T.USize, T.VSize, T, 1.0 );
	DrawStretchedTextureSegment( C, XPos+T.USize, YPos, T.USize, T.VSize, 0, 0, T.USize, T.VSize, T, 1.0 );
	
	for ( i=0; i<8; i++ )
	{
		C.DrawColor = class'DukeHUD'.default.CrosshairColor;
		if(i > 3)
		{
			DrawStretchedTextureSegment( C, XPos+T.USize*3+(class'DukeHUD'.default.CrosshairTextures[i+1].USize*j), YPos+class'DukeHUD'.default.CrosshairTextures[i+1].VSize, class'DukeHUD'.default.CrosshairTextures[i+1].USize, class'DukeHUD'.default.CrosshairTextures[i+1].VSize, 0, 0, class'DukeHUD'.default.CrosshairTextures[i+1].USize, class'DukeHUD'.default.CrosshairTextures[i+1].VSize, class'DukeHUD'.default.CrosshairTextures[i+1], 1.0 );
			j=j+1;
		}
		else
			DrawStretchedTextureSegment( C, XPos+T.USize*3+(class'DukeHUD'.default.CrosshairTextures[i+1].USize*i), YPos, class'DukeHUD'.default.CrosshairTextures[i+1].USize, class'DukeHUD'.default.CrosshairTextures[i+1].VSize, 0, 0, class'DukeHUD'.default.CrosshairTextures[i+1].USize, class'DukeHUD'.default.CrosshairTextures[i+1].VSize, class'DukeHUD'.default.CrosshairTextures[i+1], 1.0 );		
	}

	C.DrawColor = class'DukeHUD'.default.TextColor;
	TextSize( C, "Color Sample", XL, YL );
	C.SetPos( WinLeft + XPos + (T.USize*2-XL)/2,YPos);
	ClipText( C, WinLeft + XPos + (T.USize*2-XL)/2, YPos, "Color Sample");
	
	C.DrawColor = OldDrawColor;
	C.Style = OldStyle;
}

function Notify( UWindowDialogControl C, byte E )
{
	switch( E )
	{
		case DE_Change:
			switch( C )
			{
				case ThemeCombo:
					ThemeChanged();
					break;
				case BackgroundCombo:
					BackgroundChanged();
					break;
				case MouseSlider:
					MouseChanged();
					break;
				case ScaleSlider:
					ScaleChanged();
					break;
				case SubScaleSlider:
					SubScaleChanged();
					break;
				case SubtitlesCombo:
					bSubtitlesChanged();
					break;
				case SubtitlesSfxCombo:
					bSubtitlesSfxChanged();
					break;
				case GUIRedSlider:
				case GUIGreenSlider:
				case GUIBlueSlider:
					ChangeGUIToCustomColor();
					break;
				case GUITextRedSlider:
				case GUITextGreenSlider:
				case GUITextBlueSlider:
					ChangeGUITextToCustomColor();
					break;
				case IconRedSlider:
				case IconGreenSlider:
				case IconBlueSlider:
					ChangeIconsToCustomColor();
					break;
				case TranslucentIconCombo:
					bTranslucentIconsChanged();
					break;
				case CrosshairRedSlider:
				case CrosshairGreenSlider:
				case CrosshairBlueSlider:
					ChangeCrosshairToCustomColor();
					break;
				case CrosshairScaleSlider:
					CrosshairScaleChanged();
					break;
			}
	}
	Super.Notify( C, E );
}

function ThemeChanged()
{
	local string Data, Package, ExtraData, RestOfData, BackgroundName;
	local int Pos;
	local bool bColorize, bTranslucentIcons, bAugustIcons;

	if ( !bInitialized )
		return;

	Data = ThemeCombo.GetValue2();
	Package = Left( Data, InStr(Data, "|") );
	ExtraData = Right( Data, Len(Data) - InStr(Data, "|") - 1 );

	GetPlayerOwner().BroadcastMessage("Switching theme to"@ThemeCombo.GetValue());
	GetPlayerOwner().BroadcastMessage("  Package:"@Package);

	// Is it colorizable?
	Pos = InStr( ExtraData, "flag_colorizable" );
	if ( Pos > -1 )
	{
		bColorize = true;
		GetPlayerOwner().BroadcastMessage("  Type: Colorized");
	}
	else
	{
		bColorize = false;
		GetPlayerOwner().BroadcastMessage("  Type: Normal");
	}

	// Does it use translucent icons?
	Pos = InStr( ExtraData, "flag_translucenticons" );
	if ( Pos > -1 )
	{
		bTranslucentIcons = true;
		GetPlayerOwner().BroadcastMessage("  Icons: Translucent");
	}
	else
	{
		bTranslucentIcons = false;
		GetPlayerOwner().BroadcastMessage("  Icons: Normal");
	}
	
	// Does it use the August icons?
	Pos = InStr( ExtraData, "flag_augusticons" );
	if ( Pos > -1 )
	{
		bAugustIcons = true;
		GetPlayerOwner().BroadcastMessage("  Icons: August");
	}
	else
	{
		bAugustIcons = false;
		GetPlayerOwner().BroadcastMessage("  Icons: Normal");
	}

	// Load the background.
	Pos = InStr( ExtraData, "flag_background" );
	if ( Pos > -1 )
	{
		RestOfData = Right( ExtraData, Len(ExtraData) - Pos );
		Pos = InStr( RestOfData, "=" );
		if ( Pos > -1 )
		{
			RestOfData = Right( RestOfData, Len(RestOfData) - (Pos+1) );
			Pos = InStr( RestOfData, "," );
			if ( Pos > -1 )
				BackgroundName = Left( RestOfData, Pos );
			else
				BackgroundName = RestOfData;
			GetPlayerOwner().BroadcastMessage("  Background:"@BackgroundName);
		}
		else
		{
			GetPlayerOwner().BroadcastMessage("This theme does not properly specify a background (missing ='s).  Aborting.");
			return;
		}
	}
	else
	{
		GetPlayerOwner().BroadcastMessage("This theme does not specify a background.  Aborting.");
		return;
	}

	// Find the background and set the combo to it.
	Pos = BackgroundCombo.FindItemIndex( BackgroundName, true );
	if ( Pos > -1 )
	{
		// This will call background changed.
		BackgroundCombo.SetSelectedIndex( Pos );
	}
	else
	{
		GetPlayerOwner().BroadcastMessage("Could not find the specified background.  Aborting.");
		return;
	}

	// Assign everything.
	UDukeRootWindow(Root).Desktop.ThemePackage = Package;
	UDukeRootWindow(Root).Desktop.ThemeColorizable = bColorize;
	UDukeRootWindow(Root).Desktop.ThemeTranslucentIcons = bTranslucentIcons;
	UDukeRootWindow(Root).Desktop.ThemeAugustIcons = bAugustIcons;

	// Load the art.
	UDukeRootWindow(Root).Desktop.LoadArt();

	// Save changes.
	UDukeRootWindow(Root).Desktop.SaveConfig();
}

function BackgroundChanged()
{
	local string Data, Name, ExtraData, RestOfData, LayoutString, TextureName;
	local string Tiles[12];
	local int Pos, H, V, i, j, k, RightPos;
	local bool bIsSmack, bFillToWidth;
	local float aspectRatio;

	if ( !bInitialized )
		return;

	Data = BackgroundCombo.GetValue2();
	Name = Left( Data, InStr(Data, "|") );
	ExtraData = Right( Data, Len(Data) - InStr(Data, "|") - 1 );

	GetPlayerOwner().BroadcastMessage("Switching background to"@BackgroundCombo.GetValue());
	GetPlayerOwner().BroadcastMessage("  Name:"@Name);

	// What is the layout?
	Pos = InStr( ExtraData, "flag_layout" ); 
	if ( Pos > -1 )
	{
		RestOfData = Right( ExtraData, Len(ExtraData) - Pos );
		Pos = InStr( RestOfData, "=" );
		if ( Pos > -1 )
		{
			LayoutString = Mid( RestOfData, Pos+1, 3 );
			H = int(Left( LayoutString, 1 ));
			V = int(Right( LayoutString, 1 ));
			GetPlayerOwner().BroadcastMessage("  Layout:"@H$"x"$V);
		}
		else
		{
			GetPlayerOwner().BroadcastMessage("This background improperly specifies a layout (flag_layout has no ='s).  Aborting.");
			return;
		}
	}
	else
	{
		GetPlayerOwner().BroadcastMessage("This background doesn't specify a layout.  Aborting.");
		return; 
	}

	// Is it a smack?
	Pos = InStr( ExtraData, "flag_smack" );
	if ( Pos > -1 )
	{
		bIsSmack = true;
		GetPlayerOwner().BroadcastMessage("  Type: Smack");
	}
	else
	{
		bIsSmack = false;
		GetPlayerOwner().BroadcastMessage("  Type: Normal");
	}

	aspectRatio = 0.0;
	Pos = InStr( ExtraData, "ratio" );
	if ( Pos > -1 )
	{
		//aspectRatio = 
		RestOfData = Right( RestOfData, Len(RestOfData) - Pos );
		Pos = InStr( RestOfData, "=" );
		if ( Pos > -1 )
		{
			RestOfData = Right( RestOfData, Len(RestOfData) - (Pos+1) );
			Pos = InStr( RestOfData, "," );
			if ( Pos > -1 )
			{
				aspectRatio = float(Left( RestOfData, Pos ));
				RestOfData = Right( RestOfData, Len(RestOfData) - Pos );
			}
			else
			{
				aspectRatio = float(RestOfData);
				RestOfData = "";
			}
		}
		else
		{
			GetPlayerOwner().BroadcastMessage("Background ratio incorrectly defined, Aborting.");
			return;
		}

		Pos = InStr( ExtraData, "fill_width" );
		if ( Pos > -1 )
		{
			bFillToWidth = true;
		}
	}

	// Load the textures.
	RestOfData = ExtraData;
	for ( i=0; i<H; i++ )
	{
		for ( j=0; j<V; j++ )
		{
			Pos = InStr( RestOfData, "flag_texture" );
			if ( Pos > -1 )
			{
				RestOfData = Right( RestOfData, Len(RestOfData) - Pos );
				Pos = InStr( RestOfData, "=" );
				if ( Pos > -1 )
				{
					RestOfData = Right( RestOfData, Len(RestOfData) - (Pos+1) );
					Pos = InStr( RestOfData, "," );
					if ( Pos > -1 )
					{
						TextureName = Left( RestOfData, Pos );
						RestOfData = Right( RestOfData, Len(RestOfData) - Pos );
					}
					else
					{
						TextureName = RestOfData;
						RestOfData = "";
					}
					Tiles[k] = TextureName;
					GetPlayerOwner().BroadcastMessage("  Texture["$k$"]:"@TextureName@Tiles[k]);
				}
				else
				{
					GetPlayerOwner().BroadcastMessage("This background does not specify enough textures."@k@"of"@i*j@"specified. Aborting.");
					return;
				}
			}
			else
			{
				GetPlayerOwner().BroadcastMessage("This background does not specify enough textures."@k@"of"@i*j@"specified. Aborting.");
				return;
			}
			k++;
		}
	}

	// Assign everything if we got this far.
	UDukeRootWindow(Root).Desktop.BackgroundName = Name;
	UDukeRootWindow(Root).Desktop.BackgroundSmack = bIsSmack;
	UDukeRootWindow(Root).Desktop.BackgroundTileCountH = H;
	UDukeRootWindow(Root).Desktop.BackgroundTileCountV = V;
	UDukeRootWindow(Root).Desktop.BackgroundRatio = aspectRatio;
	UDukeRootWindow(Root).Desktop.BackgroundFillToWidth = bFillToWidth;
	for ( i=0; i<12; i++ )
	{
		UDukeRootWindow(Root).Desktop.BackgroundTiles[i] = Tiles[i];
	}

	// Load the new backdrop.
	UDukeRootWindow(Root).Desktop.LoadBackdrop();

	// Save configuration.
	UDukeRootWindow(Root).Desktop.SaveConfig();
}

function ChangeGUIToCustomColor()
{
	local Color C;

	C.R = GUIRedSlider.GetValue();
	C.G = GUIGreenSlider.GetValue();
	C.B = GUIBlueSlider.GetValue();

	class'DukeHUD'.default.HUDColor = C;
	LookAndFeel.colorGUIWindows = C;
	
}

function ChangeCrosshairToCustomColor()
{
	local Color C;

	C.R = CrosshairRedSlider.GetValue();
	C.G = CrosshairGreenSlider.GetValue();
	C.B = CrosshairBlueSlider.GetValue();

	class'DukeHUD'.default.CrosshairColor = C;
}

function ChangeIconsToCustomColor()
{
	local Color C;

	C.R = IconRedSlider.GetValue();
	C.G = IconGreenSlider.GetValue();
	C.B = IconBlueSlider.GetValue();

	LookAndFeel.colorIcons = C;
	
}

function ChangeGUITextToCustomColor()
{
	local Color C;

	C.R = GUITextRedSlider.GetValue();
	C.G = GUITextGreenSlider.GetValue();
	C.B = GUITextBlueSlider.GetValue();

	class'DukeHUD'.default.TextColor = C;
	LookAndFeel.DefaultTextColor = C;
}

function ResetGUISliderValues( optional bool bNotify )
{
	local Color C;

	C = class'DukeHUD'.default.HUDColor;
	GUIRedSlider.SetValue( C.R, bNotify );
	GUIGreenSlider.SetValue( C.G, bNotify );
	GUIBlueSlider.SetValue( C.B, bNotify );

	C = class'DukeHUD'.default.TextColor;
	GUITextRedSlider.SetValue( C.R, bNotify );
	GUITextGreenSlider.SetValue( C.G, bNotify );
	GUITextBlueSlider.SetValue( C.B, bNotify );

	C = LookAndFeel.default.colorIcons;
	IconRedSlider.SetValue( C.R, bNotify );
	IconGreenSlider.SetValue( C.G, bNotify );
	IconBlueSlider.SetValue( C.B, bNotify );

	C = class'DukeHUD'.default.CrosshairColor;
	CrosshairRedSlider.SetValue( C.R, bNotify );
	CrosshairGreenSlider.SetValue( C.G, bNotify );
	CrosshairBlueSlider.SetValue( C.B, bNotify );
}	

function SaveConfigs()
{
	GetPlayerOwner().SaveConfig();
	class'DukeHUD'.static.StaticSaveConfig();
	Root.Console.SaveConfig();
	LookAndFeel.SaveConfig();

	Super.SaveConfigs();
}

function MouseChanged()
{
	if ( bInitialized )
	{
		Root.Console.MouseScale = (MouseSlider.Value / 100);
		Root.Console.SaveConfig();
	}
}

function ScaleChanged()
{
	if(ScaleSlider.Value == 1){
		Class'DukeHUD'.default.HUDScale = 1.0;
	} else {
		Class'DukeHUD'.default.HUDScale = 1.0 + ((ScaleSlider.Value / 8) * 0.5);
	}
}

function SubScaleChanged()
{
	if(SubScaleSlider.Value == 1){
		Class'DukeHUD'.default.SubScale = 1.0;
	} else {
		Class'DukeHUD'.default.SubScale = 1.0 + ((SubScaleSlider.Value / 10) * 0.5);
	}
}

function bSubtitlesChanged()
{
	if (SubtitlesCombo.bChecked)
		//class'DukeHUD'.default.bSubtitles = true;
		bool(GetPlayerOwner().ConsoleCommand("SET DukeHUD bSubtitles true"));
	else
		bool(GetPlayerOwner().ConsoleCommand("SET DukeHUD bSubtitles false"));

}

function bSubtitlesSfxChanged()
{
	if (SubtitlesSfxCombo.bChecked)
		bool(GetPlayerOwner().ConsoleCommand("SET DukeHUD bSubtitlesSfx true"));
	else
		bool(GetPlayerOwner().ConsoleCommand("SET DukeHUD bSubtitlesSfx false"));
}

function bTranslucentIconsChanged()
{
	if (TranslucentIconCombo.bChecked)
		UDukeRootWindow(Root).Desktop.ThemeTranslucentIcons = true;
	else
		UDukeRootWindow(Root).Desktop.ThemeTranslucentIcons = false;
}

function CrosshairScaleChanged()
{
	if(CrosshairScaleSlider.Value == 1){
		Class'DukeHUD'.default.CrosshairScale = 1.0;
	} else {
		Class'DukeHUD'.default.CrosshairScale = CrosshairScaleSlider.Value;
	}
}

DefaultProperties
{
	ThemeText="Window Theme"
	ThemeHelp="Select a visual theme for the windowing system."
	BackgroundText="Desktop Background"
	BackgroundHelp="Select a desktop background for the windowing system."
	MouseText="Mouse Speed"
	MouseHelp="Adjust the speed of the mouse in the user interface."

	ScaleText = "HUD Scale"
	ScaleHelp = "Tweak the scale of the HUD"

	SubScaleText = "Subtitle Scale"
	SubScaleHelp = "Tweak the scale of the Subtitles"

	SubtitlesText = "Subtitles"
	SubtitlesHelp = "Enable/Disable subtitles"
	SubtitlesSfxText = "Subtitles SFX"
	SubtitlesSfxHelp = "Enable/Disable subtitles sfx"

	//SubPosText = "Subtitle YPos"
	//SubPosHelp = "Change the Y-position of the subtitles"

	ControlOffset=2.000000

	GUIRedText="HUD Color Red"
	GUIRedHelp="Set HUD red component."
	GUIGreenText="HUD Color Green"
	GUIGreenHelp="Set HUD green component."
	GUIBlueText="HUD Color Blue"
	GUIBlueHelp="Set HUD blue component"
	GUITextRedText="Text Color Red"
	GUITextRedHelp="Set HUD text red component."
	GUITextGreenText="Text Color Green"
	GUITextGreenHelp="Set HUD text green component."
	GUITextBlueText="Text Color Blue"
	GUITextBlueHelp="Set HUD text blue component."
	IconRedText="Icon Color Red"
	IconRedHelp="Set icon color red component."
	IconGreenText="Icon Color Green"
	IconGreenHelp="Set icon color green component."
	IconBlueText="Icon Color Blue"
	IconBlueHelp="Set icon color blue component."
	TranslucentIconText="Translucent Icons"
	TranslucentIconHelp="Will swap between translucent/non-Icons"
	CrosshairRedText="Crosshair Color Red"
	//CrosshairRedHelpText="Set crosshair color blue component."
	CrosshairGreenText="Crosshair Color Green"
	//CrosshairGreenHelpText="Set crosshair color blue component."
	CrosshairBlueText="Crosshair Color Blue"
	//CrosshairBlueHelpText="Set crosshair color blue component."
	CrosshairScaleText="Crosshair Scale"
}
