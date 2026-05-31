class WDlgAboutDukeEd : public WDialog
{
	DECLARE_WINDOWCLASS(WDlgAboutDukeEd,WDialog,UnrealEd)

	// Variables.
	WButton CloseButton;
	//HBITMAP bitmapTOTD;
	//BITMAP bm;

	// Constructor.
	WDlgAboutDukeEd( UObject* InContext, WWindow* InOwnerWindow )
	:	WDialog			( TEXT("About DukeEd"), IDDIALOG_DUKEED, InOwnerWindow )
	,	CloseButton		( this, IDOK,			FDelegate(this,(TDelegate)&WDlgAboutDukeEd::OnClose) )
	{
		//bitmapTOTD = (HBITMAP)LoadImageA(hInstance, MAKEINTRESOURCEA(IDMN_ABOUT_DUKEED), IMAGE_BITMAP, 0, 0, LR_DEFAULTCOLOR );
		//check(bitmapTOTD);
		//GetObjectA( bitmapTOTD, sizeof(BITMAP), (LPSTR)&bm );
	}

	// WDialog interface.
	void OnInitDialog()
	{
		WDialog::OnInitDialog();
	}
	void OnPaint()
	{
		WDialog::OnPaint();

		/*
		PAINTSTRUCT PS;
		HDC hDC = BeginPaint( *this, &PS ),
			hdcMem, hdcWnd;
		HBITMAP hBitmap, hbitmapold;

		// Display the bitmap
		hdcWnd = GetDC( hWnd );
		hdcMem = CreateCompatibleDC( hdcWnd );
		hBitmap = CreateCompatibleBitmap( hdcWnd, bm.bmWidth, bm.bmHeight );
		hbitmapold = (HBITMAP)SelectObject( hdcMem, bitmapTOTD );
		
		BitBlt( hDC,
			4, 4,
			bm.bmWidth, bm.bmHeight,
			hdcMem,
			0, 0,
			SRCCOPY
		);

		SelectObject( hdcMem, hbitmapold );
		DeleteObject( hBitmap );
		ReleaseDC( hWnd, hdcWnd );
		DeleteDC( hdcMem );

		EndPaint( *this, &PS );
		*/
	}
	virtual void DoModeless( UBOOL bShow )
	{
		_Windows.AddItem( this );
		hWnd = CreateDialogParamA(hInstance, MAKEINTRESOURCEA(IDDIALOG_DUKEED), OwnerWindow?OwnerWindow->hWnd:NULL, (DLGPROC)StaticDlgProc, (LPARAM)this);
		if( !hWnd )
			appGetLastError();
		Show( bShow );
	}
	void OnClose()
	{
		EndDialogTrue();
	}
};

/*-----------------------------------------------------------------------------
	The End.
-----------------------------------------------------------------------------*/

