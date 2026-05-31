class UDukePasswordWindow extends UWindowFramedWindow;

var UWindowSmallCloseButton CloseButton;
var UWindowSmallButton OKButton;
var localized string OKText;

function Created()
{
	Super.Created();

	OKButton = UWindowSmallButton(CreateWindow(class'UWindowSmallButton', WinWidth-108, WinHeight-24, 68, 36));
	CloseButton = UWindowSmallCloseButton(CreateWindow(class'UWindowSmallCloseButton', WinWidth-56, WinHeight-24, 72, 36));
	OKButton.Register(UDukePasswordCW(ClientArea));
	OKButton.SetText(OKText);
	SetSizePos();
	bLeaveOnScreen = True;
}

function ResolutionChanged(float W, float H)
{
	Super.ResolutionChanged(W, H);
	SetSizePos();
}

function SetSizePos()
{
	SetSize(420, 170); //Lolz

	WinLeft = Int((Root.WinWidth - WinWidth) / 2);
	WinTop = Int((Root.WinHeight - WinHeight) / 2);
}

function Resized()
{
	Super.Resized();
	ClientArea.SetSize(ClientArea.WinWidth, ClientArea.WinHeight);
	//ClientArea.SetSize(ClientArea.WinWidth, ClientArea.WinHeight-32);
}

function BeforePaint(Canvas C, float X, float Y)
{
	Super.BeforePaint(C, X, Y);

	OKButton.WinLeft = ClientArea.WinLeft+ClientArea.WinWidth-OKButton.WinWidth-CloseButton.WinWidth;
	OKButton.WinTop = ClientArea.WinTop+ClientArea.WinHeight-36;
	CloseButton.WinLeft = ClientArea.WinLeft+ClientArea.WinWidth-CloseButton.WinWidth;
	CloseButton.WinTop = ClientArea.WinTop+ClientArea.WinHeight-36;
}

function Paint(Canvas C, float X, float Y)
{
	local Texture T;

	T = GetLookAndFeelTexture();
	DrawUpBevel( C, ClientArea.WinLeft, ClientArea.WinTop + ClientArea.WinHeight + OKButton.WinHeight, ClientArea.WinWidth, 24, T);
	OKButton.BringToFront();
	CloseButton.BringToFront();
	Super.Paint(C, X, Y);
}

function Close(optional bool bByParent)
{
	Super.Close(bByParent);
	Root.Console.CloseUWindow();
}

DefaultProperties
{
	WindowTitle="Enter Server Password"
	ClientClass=class'UDukePasswordCW'
	OKText="OK"
}