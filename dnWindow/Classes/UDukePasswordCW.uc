class UDukePasswordCW extends UWindowDialogClientWindow;

var string URL;

var UWindowComboControl PasswordCombo;
var UWindowLabelControl PasswordLabel;
var localized string	PasswordText;

var config string		PasswordHistory[10];

function Created()
{
	local float EditWidth;
	local int i;
	local Color TC;

	Super.Created();

	EditWidth = WinWidth - 140;

	PasswordLabel = UWindowLabelControl(CreateControl(class'UWindowLabelControl', 1, 1, 1, 1));
	PasswordLabel.SetText(PasswordText);
	PasswordLabel.SetFont(F_Normal);
	PasswordLabel.Align = TA_Right;

	PasswordCombo = UWindowComboControl(CreateControl(class'UWindowComboControl', 20, 20, EditWidth, 1));

	PasswordCombo.SetFont( F_Normal );
	PasswordCombo.SetEditable( true );
	PasswordCombo.Align = TA_Right;

	for (i=0; i<10; i++)
		if (PasswordHistory[i] != "")
			PasswordCombo.AddItem(PasswordHistory[i]);
}

function BeforePaint(Canvas C, float X, float Y)
{
	local float EditWidth;
	local float XL, YL;

	C.Font = Root.Fonts[PasswordCombo.Font];
	TextSize(C, PasswordCombo.Text, XL, YL);

	EditWidth = WinWidth - XL - 100;

	PasswordLabel.WinTop = ((WinHeight-PasswordCombo.WinHeight) / 2) - PasswordLabel.WinHeight*0.5;
	//PasswordLabel.WinTop = PasswordLabel.WinHeight;
	
	PasswordCombo.WinLeft = PasswordLabel.WinWidth;
	
	PasswordCombo.WinTop = PasswordCombo.WinHeight-15;
	//PasswordCombo.WinTop = (WinHeight-PasswordCombo.WinHeight) / 2;
	PasswordCombo.SetSize(EditWidth, PasswordCombo.WinHeight*0.5 - YL);
	PasswordCombo.EditBoxWidth = PasswordCombo.WinWidth - XL;

	Super.BeforePaint(C, X, Y);
}

function Notify(UWindowDialogControl C, byte E)
{
	Super.Notify(C, E);

	if((C == PasswordCombo && E == DE_EnterPressed) ||
	   (C == UDukePasswordWindow(ParentWindow).OKButton && E == DE_Click))
		Connect();
}

function Connect()
{
	local int i;
	local bool HistoryItem;
	local UWindowComboListItem Item;
	local string P;

	P = PasswordCombo.GetValue();
	if(P == "")
	{
		PasswordCombo.BringToFront();
		return;
	}
	
	for (i=0; i<10; i++)
	{
		if (PasswordHistory[i] ~= P)
			HistoryItem = True;
	}
	if (!HistoryItem)
	{
		PasswordCombo.InsertItem(P);
		while(PasswordCombo.List.Items.Count() > 10)
			PasswordCombo.List.Items.Last.Remove();

		Item = UWindowComboListItem(PasswordCombo.List.Items.Next);
		for (i=0; i<10; i++)
		{
			if(Item != None)
			{
				PasswordHistory[i] = Item.Value;
				Item = UWindowComboListItem(Item.Next);
			}
			else
				PasswordHistory[i] = "";
		}			
	}
	SaveConfig();
	PasswordCombo.ClearValue();
	GetParent(class'UWindowFramedWindow').Close();
	DukeConsole(Root.Console).ConnectWithPassword(URL, P);
}

DefaultProperties
{
	PasswordText="Password:"
}