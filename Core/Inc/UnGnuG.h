/*=============================================================================
	UnGnuG.h: Unreal definitions for Gnu G++. Modernized for Android/ARM64.
	Copyright 1997-1999 Epic Games, Inc. All Rights Reserved.
=============================================================================*/

/*----------------------------------------------------------------------------
	Platform compiler definitions.
----------------------------------------------------------------------------*/

#ifdef __arm64__
	#define __UNIX__  1
	#define __LINUX__ 1
	#define __ARM64__ 1
    #define __ARM_ARCH_8A__ 1
#elif defined(__aarch64__)
	#define __UNIX__  1
	#define __LINUX__ 1
	#define __ARM64__ 1
#elif defined(__arm__)
	#define __UNIX__  1
	#define __LINUX__ 1
	#define __ARM__   1
#elif defined(__i386__) || defined(__x86_64__)
	#define __UNIX__  1
	#define __LINUX__ 1
    #define __INTEL__ 1
#else
	#define __UNIX__  1
	#define __LINUX__ 1
#endif

// Stack control.
#include <signal.h>
#include <setjmp.h>
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

class __Context
{
public:
	__Context() { memcpy(Last, Env, sizeof(jmp_buf)); }
	~__Context() { /* memcpy(Env, Last, sizeof(jmp_buf)); */ }
	static void StaticInit();
	static jmp_buf Env;

protected:
	static void HandleSIGSEGV( int Sig );
	static struct sigaction Act;
	jmp_buf Last;
};

/*----------------------------------------------------------------------------
	Platform specifics types and defines.
----------------------------------------------------------------------------*/

// Undo any Windows defines.
#undef BYTE
#undef WORD
#undef DWORD
#undef INT
#undef FLOAT
#undef MAXBYTE
#undef MAXWORD
#undef MAXDWORD
#undef MAXINT
#undef VOID
#undef CDECL

// Make sure HANDLE is defined.
#define HANDLE unsigned int
#define HINSTANCE void*

// Sizes.
enum {DEFAULT_ALIGNMENT = 8 }; // Default boundary to align memory allocations on.
enum {CACHE_LINE_SIZE   = 64}; // Cache line size (64 is common for ARM64).
#define GCC_PACK(n) __attribute__((packed,aligned(n)))

// Optimization macros
#define DISABLE_OPTIMIZATION
#define ENABLE_OPTIMIZATION

// Function type macros.
#define DLL_IMPORT
#define DLL_EXPORT			extern "C"
#define DLL_EXPORT_CLASS
#define VARARGS
#define CDECL
#define STDCALL
#define FORCEINLINE inline __attribute__((always_inline))
#define __forceinline inline __attribute__((always_inline))
#define ZEROARRAY 0 /* Zero-length arrays in structs */
#define __cdecl
#define __fastcall

// Variable arguments.
#define GET_VARARGS(msg,len,fmt)	\
{	\
	va_list ArgPtr;	\
	va_start( ArgPtr, fmt );	\
	vsnprintf( msg, len, fmt, ArgPtr );	\
	va_end( ArgPtr );	\
}

#define GET_VARARGS_RESULT(msg,len,fmt,result)	\
{	\
	va_list ArgPtr;	\
	va_start( ArgPtr, fmt );	\
	result = vsnprintf( msg, len, fmt, ArgPtr );	\
	va_end( ArgPtr );	\
}

// Compiler name.
#define COMPILER "Compiled with GNU g++ ("__VERSION__")"

// Unsigned base types.
typedef unsigned char		BYTE;		// 8-bit  unsigned.
typedef unsigned short		_WORD;		// 16-bit unsigned.
typedef unsigned int		DWORD;		// 32-bit unsigned.
typedef unsigned long long	QWORD;		// 64-bit unsigned.

// Signed base types.
typedef	signed char			SBYTE;		// 8-bit  signed.
typedef signed short		SWORD;		// 16-bit signed.
typedef signed int  		INT;		// 32-bit signed.
typedef signed long long	SQWORD;		// 64-bit signed.
#ifndef __int64
typedef signed long long	__int64;
#endif

// Character types.
typedef char			    ANSICHAR;	// An ANSI character.
typedef unsigned short      UNICHAR;	// A unicode character.
typedef unsigned char		ANSICHARU;	// An ANSI character.
typedef unsigned short      UNICHARU;	// A unicode character.

#include <stddef.h>

// Other base types.
typedef signed int			UBOOL;		// Boolean 0 (false) or 1 (true).
typedef float				FLOAT;		// 32-bit IEEE floating point.
typedef double				DOUBLE;		// 64-bit IEEE double.
typedef size_t              SIZE_T;     // Corresponds to C SIZE_T.

// Bitfield type.
typedef unsigned int		BITFIELD;	// For bitfields.

// Make sure characters are signed.
#ifdef __CHAR_UNSIGNED__
	// #error "Bad compiler option: Characters must be signed"
#endif

// Strings.
#define LINE_TERMINATOR TEXT("\n")
#define PATH_SEPARATOR TEXT("/")
#define DLLEXT TEXT(".so")

// NULL.
#undef NULL
#define NULL 0

// Package implementation.
#define IMPLEMENT_PACKAGE_PLATFORM(pkgname) \
	extern "C" {HINSTANCE hInstance;} \
	BYTE GLoaded##pkgname;

// Platform support options.
#define PLATFORM_NEEDS_ARRAY_NEW 1
#define FORCE_ANSI_LOG           1

// OS unicode function calling.
#define TCHAR_CALL_OS(funcW,funcA) (funcA)
#define TCHAR_TO_ANSI(str) str
#define ANSI_TO_TCHAR(str) str

// !! Fixme: This is a workaround.
#define GCC_OPT_INLINE

// Memory
#define appAlloca(size) alloca((size+7)&~7)

// extern CORE_API UBOOL GTimestamp; // Removed to avoid linkage conflict
extern CORE_API DOUBLE GSecondsPerCycle;
CORE_API DOUBLE appSecondsSlow();

//
// Round a floating point number to an integer.
//
#define DEFINED_appRound 1
inline INT appRound( FLOAT F )
{
	return (INT)(F + 0.5f);
}

//
// CPU cycles, related to GSecondsPerCycle.
//
#define DEFINED_appCycles 1
inline DWORD appCycles()
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (DWORD)(ts.tv_sec * 1000000000LL + ts.tv_nsec);
}

//
// Seconds, arbitrarily based.
//
#define DEFINED_appSeconds 1
inline DOUBLE appSeconds()
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (DOUBLE)ts.tv_sec + (DOUBLE)ts.tv_nsec / 1000000000.0;
}

//
// Memory copy.
//
#define DEFINED_appMemcpy 1
inline void appMemcpy( void* Dest, const void* Src, INT Count )
{
	memcpy( Dest, Src, Count );
}

//
// Memory zero.
//
#define DEFINED_appMemzero 1
inline void appMemzero( void* Dest, INT Count )
{
	memset( Dest, 0, Count );
}

/*----------------------------------------------------------------------------
	Globals.
----------------------------------------------------------------------------*/

// System identification.
extern "C"
{
	extern HINSTANCE      hInstance;
	extern CORE_API UBOOL GIsMMX;
	extern CORE_API UBOOL GIsPentiumPro;
	extern CORE_API UBOOL GIsKatmai;
	extern CORE_API UBOOL GIsK6;
	extern CORE_API UBOOL GIs3DNow;
	extern CORE_API UBOOL GTimestamp;
}

// Module name
extern ANSICHAR GModule[32];

/*----------------------------------------------------------------------------
	The End.
----------------------------------------------------------------------------*/
