/*=============================================================================
	UnAndroid.cpp: Unreal Android-specific core code.
	Copyright 1997-1999 Epic Games, Inc. All Rights Reserved.

	Revision history:
		* Created by Gemini CLI
=============================================================================*/

#include "../../Engine/Src/EnginePrivate.h"
#include <unistd.h>
#include <sys/stat.h>
#include <android/log.h>

/*-----------------------------------------------------------------------------
	Functions.
-----------------------------------------------------------------------------*/

CORE_API void appRequestExit( UBOOL Force )
{
	__android_log_print(ANDROID_LOG_INFO, "Duke4", "appRequestExit(%i)", Force);
	exit(0);
}

CORE_API const TCHAR* appGetSystemErrorMessage( INT Error )
{
	static TCHAR Msg[1024];
	appStrcpy(Msg, TEXT("Unknown Error"));
	return Msg;
}

/*-----------------------------------------------------------------------------
	Clipboard.
-----------------------------------------------------------------------------*/

CORE_API void appClipboardCopy( const TCHAR* Str )
{}

CORE_API FString appClipboardPaste()
{
	return TEXT("");
}

/*-----------------------------------------------------------------------------
	Guard.
-----------------------------------------------------------------------------*/

CORE_API void appHandleCriticalError()
{
	exit(1);
}

/*-----------------------------------------------------------------------------
	Timing.
-----------------------------------------------------------------------------*/

CORE_API void appSleep( FLOAT Seconds )
{
	usleep( (useconds_t)(Seconds * 1000000.0) );
}

/*-----------------------------------------------------------------------------
	Main Init/Exit.
-----------------------------------------------------------------------------*/

CORE_API void appInit( const TCHAR* InPackage, const TCHAR* InCmdLine, FMalloc* InMalloc, FOutputDevice* InLog, FOutputDeviceError* InError, FFeedbackContext* InWarn, FFileManager* InFileManager, FConfigCache*(*ConfigFactory)(), UBOOL RequireConfig )
{
	GIsStarted = 1;
	appStrcpy( GPackage, InPackage );
	
	GMalloc = InMalloc;
	GLog = InLog;
	GError = InError;
	GWarn = InWarn;
	GFileManager = InFileManager;

	__android_log_print(ANDROID_LOG_INFO, "Duke4", "appInit: %s", appToAnsi(InCmdLine));
}

CORE_API void appPreExit()
{}

CORE_API void appExit()
{
	GIsStarted = 0;
}

/*-----------------------------------------------------------------------------
	The End.
-----------------------------------------------------------------------------*/
