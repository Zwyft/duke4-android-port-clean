#ifndef __KERNEL_H__
#define __KERNEL_H__
//****************************************************************************
//**
//**    KERNEL.H
//**    Header - Kernel
//**
//****************************************************************************
//============================================================================
//    HEADERS
//============================================================================
//#define KRNINC_MFC
#include "KrnBuild.h"
#include "KrnInc.h"
#include "KrnTypes.h"
#include "KrnDefs.h"
#include "StrMain.h"
#include "CorMain.h"

//============================================================================
//    DEFINITIONS / ENUMERATIONS / SIMPLE TYPEDEFS
//============================================================================
//============================================================================
//    CLASSES / STRUCTURES
//============================================================================
class WinVersion
{
public:
	unsigned short major;
	unsigned short minor;
public:
	WinVersion(void) : major(0),minor(0) {}
	void set(unsigned long Major,unsigned long Minor) {major=(unsigned short)Major;minor=(unsigned short)Minor;}
	unsigned long equal_or_better(unsigned short Major,unsigned short Minor)
	{
		if (major<Major)
			return false;
		if (major>Major)
			return true;
		if (minor<Minor)
			return false;
		return true;
	}
};
//============================================================================
//    GLOBAL DATA
//============================================================================
extern unsigned long is_win2k;
extern unsigned long is_new_gui;
//============================================================================
//    GLOBAL FUNCTIONS
//============================================================================
KRN_API void* KRN_GetModuleHandle();
KRN_API unsigned long KRN_GetDllVersion(const char *name,WinVersion *version);

//============================================================================
//    INLINE CLASS METHODS
//============================================================================
//============================================================================
//    TRAILING HEADERS
//============================================================================

//****************************************************************************
//**
//**    END HEADER KERNEL.H
//**
//****************************************************************************
#endif // __KERNEL_H__
