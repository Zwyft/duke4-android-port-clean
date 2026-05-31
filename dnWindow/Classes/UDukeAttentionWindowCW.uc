//==========================================================================
// 
// FILE:			UDukeAttentionWindowCW.uc
// 
// AUTHOR:			hetsen
// 
// DESCRIPTION:		Simple Window with one message in the center
// 
//==========================================================================
class UDukeAttentionWindowCW extends UDukeDialogClientWindow;

var UWindowLabelControl		AttentionLabel;

var localized string		AttentionText;
var localized string		AttentionHelp;

var bool					bInNotify;

//==========================================================================================
//	Created
//==========================================================================================
function Created() 
{
	AttentionLabel = UWindowLabelControl( CreateControl(class'UWindowLabelControl', 1, 1, 1, 1) );
	AttentionLabel.SetText(AttentionText);
	AttentionLabel.SetFont(F_Normal);
	AttentionLabel.Align = TA_Right;

	bInNotify = false;

	Super.Created();
}

function BeforePaint( canvas C, float X, float Y )
{
	local int CenterWidth;
	local int CColLeft, CColRight;

	Super.BeforePaint( C, X, Y );

	CenterWidth = (WinWidth/4)*3;
	CColLeft = (WinWidth / 2) - 7;
	CColRight = (WinWidth / 2) + 7;

	AttentionLabel.AutoSize( C );
    AttentionLabel.SetFont(F_Normal);

    AttentionLabel.WinLeft = (WinWidth - AttentionLabel.WinWidth) / 2;
    AttentionLabel.WinTop = (WinHeight - AttentionLabel.WinHeight) / 2;
}

DefaultProperties
{
	AttentionText="Please wait.."
	AttentionHelp="Attention"
}