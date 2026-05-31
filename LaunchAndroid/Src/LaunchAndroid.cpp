/*=============================================================================
	LaunchAndroid.cpp: Android launcher using SDL2.
	Copyright 1997-1999 Epic Games, Inc. All Rights Reserved.

	Revision history:
		* Created by Gemini CLI
=============================================================================*/

#include "../../Engine/Src/EnginePrivate.h"
#include <SDL2/SDL.h>
#include <android/log.h>

/*-----------------------------------------------------------------------------
	Global variables.
-----------------------------------------------------------------------------*/

extern "C" {TCHAR GPackage[64]=TEXT("Launch");}

// Log file.
#include "FOutputDeviceFile.h"
FOutputDeviceFile Log;

// Error handler.
#include "FOutputDeviceAnsiError.h"
FOutputDeviceAnsiError Error;

// Feedback.
#include "FFeedbackContextAnsi.h"
FFeedbackContextAnsi Warn;

// File manager.
#include "FFileManagerLinux.h"
FFileManagerLinux FileManager;

// Config.
#include "FConfigCacheIni.h"

// Malloc.
#include "FMallocAnsi.h"
FMallocAnsi Malloc;

/*-----------------------------------------------------------------------------
	Main entry point.
-----------------------------------------------------------------------------*/

int main( int argc, char* argv[] )
{
	__android_log_print(ANDROID_LOG_INFO, "Duke4", "Starting Duke4 Android...");

    // SDL Initialization
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_AUDIO | SDL_INIT_TIMER) < 0) {
        __android_log_print(ANDROID_LOG_ERROR, "Duke4", "SDL_Init failed: %s", SDL_GetError());
        return 1;
    }

	// Remember instance.
	GIsStarted     = 1;
	const TCHAR* CmdLine = TEXT(""); // FIXME: Get command line from SDL/Android
	appStrcpy( GPackage, appPackage() );

	// Begin guarded code.
	try
	{
		// Init core.
		GIsClient = GIsGuarded = 1;
		appInit( GPackage, CmdLine, &Malloc, &Log, &Error, &Warn, &FileManager, FConfigCacheIni::Factory, 1 );

		// Init mode.
		GIsServer     = 1;
		GIsClient     = 1;
		GIsEditor     = 0;
		GIsScriptable = 1;
		GLazyLoad     = 0;

		// Init engine.
		UEngine* Engine = InitEngine(0);
		if( Engine )
		{
			// Start main engine loop.
			if( !GIsRequestingExit )
				MainLoop( Engine, FALSE );
		}

		// Clean shutdown.
		appPreExit();
		GIsGuarded = 0;
	}
	catch( ... )
	{
		// Crashed.
		__android_log_print(ANDROID_LOG_ERROR, "Duke4", "Engine crashed!");
	}

	appExit();
    SDL_Quit();
	GIsStarted = 0;
	return 0;
}
