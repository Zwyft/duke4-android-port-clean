//===========================================================================
//	ABreakableGlass.h
//	John Pollard
//===========================================================================

	// Constructor
	ABreakableGlass();

	void DrawGlass(void *VoidFrame);
	
	INT* GetOptimizedRepList(BYTE* InDefault, FPropertyRetirement* Retire, INT* Ptr, UPackageMap* Map);

    virtual UPrimitive  *GetPrimitive() const;
	virtual void Destroy();	

/*-----------------------------------------------------------------------------
	The End.
-----------------------------------------------------------------------------*/
