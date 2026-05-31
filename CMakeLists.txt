cmake_minimum_required(VERSION 3.22)

# ======================================================================================================================
# Root Solution.
# ======================================================================================================================
project(Duke4)

# ======================================================================================================================
# Integrity
# ======================================================================================================================
if(${CMAKE_SOURCE_DIR} STREQUAL ${CMAKE_BINARY_DIR})
	message( FATAL_ERROR "In-source builds not allowed. Please specify a build directory!")
endif()

# ======================================================================================================================
# Modules
# ======================================================================================================================
set(CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/CMakeModules")

# Include our common functions
include(${CMAKE_MODULE_PATH}/common_functions.cmake)

# ======================================================================================================================
# Folders
# ======================================================================================================================
set_property(GLOBAL PROPERTY USE_FOLDERS ON)

# ======================================================================================================================
# Output binaries to above directory.
# ======================================================================================================================
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_SOURCE_DIR}/../Game/System)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY_DEBUG ${CMAKE_SOURCE_DIR}/../Game/System)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY_RELEASE ${CMAKE_SOURCE_DIR}/../Game/System)

# ======================================================================================================================
# Features
# ======================================================================================================================
option(ENABLE_BUGSLAYER "Turn on BugSlayer implementation." ON)
option(ENABLE_64BITS "Enable x64 bits builds." OFF)

# ======================================================================================================================
# Definitions
# ======================================================================================================================
message(STATUS "CMAKE_SYSTEM_NAME: ${CMAKE_SYSTEM_NAME}")
if(CMAKE_SYSTEM_NAME MATCHES "Windows")
    # Visual Studio MSBuild
    if (MSVC)
        # Set NASM Paths
        set(CMAKE_ASM_NASM_COMPILER "${CMAKE_CURRENT_SOURCE_DIR}/bin/nasm/NASM.EXE")
        add_link_options("/LARGEADDRESSAWARE")
        add_link_options("/NXCOMPAT:NO")
        add_link_options("/SAFESEH:NO")
        add_compile_definitions(_CRT_NO_VA_START_VALIDATION)
        add_compile_options("/Zp4")
        add_compile_definitions(WINDOWS_IGNORE_PACKING_MISMATCH)
        add_compile_options("/Zc:wchar_t-")
        add_compile_options("/MP")
        add_compile_definitions(_CRT_SECURE_NO_WARNINGS)
		if (${ENABLE_BUGSLAYER})
			add_compile_definitions(BUGSLAYER_ENABLE)
		endif()
        add_definitions( "/wd4661 /wd4477 /wd6004 /wd4731 /wd4667 /wd4838 /wd4091 /wd4005 /wd4002 /wd4113 /wd4017 /wd4288" )
        link_directories(Libs/VC6)
    else()
        message(NOTICE: "The CMakeLists.txt isn't ready for other compilers isn't ready yet.")
    endif()
elseif(CMAKE_SYSTEM_NAME MATCHES "Android")
    message(STATUS "Building for Android")
    add_definitions(-D__ANDROID__ -D__UNIX__ -D__LINUX__)
    add_compile_options(-fPIC -fvisibility=hidden)
    
    # Include SDL2
    add_subdirectory(ThirdParty/SDL2)
    set(SDL2_LIBRARIES SDL2)

    # NDK specifics
    add_definitions(-DANDROID)
else() # GCC/clang/mingw
    message(NOTICE: "The CMakeLists.txt isn't ready for Linux Yet.")
endif()

# ======================================================================================================================
# Configuration File
# ======================================================================================================================
configure_file(
	"${CMAKE_SOURCE_DIR}/EngineClasses.h.in"
	"${CMAKE_SOURCE_DIR}/Engine/Inc/EngineClasses.h"
)

# ======================================================================================================================
# Thirdparty Implementations
# ======================================================================================================================
# Assimp
include_directories(ThirdParty/Assimp/Inc)
link_directories(ThirdParty/Assimp/Lib)

# Freetype
include_directories(ThirdParty/Freetype/include)

# Fortify
include_directories(ThirdParty/Fortify/Inc)

# S3 Texture Compression
include_directories(ThirdParty/S3tc/Inc)
link_directories(ThirdParty/S3tc/Lib)

if(CMAKE_SYSTEM_NAME MATCHES "Windows")
    # DirectX 8
    include_directories(ThirdParty/DirectX8/Inc)
    link_directories(ThirdParty/DirectX8/Lib)
	
	# DirectX 9-11 (June 2010 SDK)
    add_compile_definitions(DIRECTINPUT_VERSION=0x0800)
    include_directories(ThirdParty/DirectX2010/Inc)
    link_directories(ThirdParty/DirectX2010/Lib/x86)

    # Bugslayer
    if (${ENABLE_BUGSLAYER})
        include_directories(ThirdParty/Bugslayer/Inc)
        link_directories(ThirdParty/Bugslayer/Lib)
    endif()

    # Mrg
    include_directories(ThirdParty/Mrg/Inc)
    link_directories(ThirdParty/Mrg/Lib)

    # Glide
    include_directories(ThirdParty/Glide/Inc)
    link_directories(ThirdParty/Glide/Lib)

    # C3stk
    include_directories(ThirdParty/C3stk/Inc)
    link_directories(ThirdParty/C3stk/Lib)

    # Bink & Smack
    include_directories(ThirdParty/Bink/Inc)
    link_directories(ThirdParty/Bink/Lib)

    # Microsoft Speech SDK 4.0
    include_directories(ThirdParty/MicrosoftSpeechSDK40/Inc)
    link_directories(ThirdParty/MicrosoftSpeechSDK40/Lib)

    # Miles Sound System
    include_directories(ThirdParty/MilesSoundSystem/Inc)
    link_directories(ThirdParty/MilesSoundSystem/Lib)
	
    # PNG
    include_directories(ThirdParty/libpng/include)
    link_directories(ThirdParty/libpng/$<IF:$<CONFIG:Debug>,debug,release>/lib)
endif()

# ======================================================================================================================
# Projects.
# ======================================================================================================================

#PCLaunch
if(NOT ANDROID)
    add_subdirectory(DukeEd)
    add_subdirectory(Launch)
else()
    add_subdirectory(LaunchAndroid) 
endif()

#UnrealEngine
add_subdirectory(Core/Src)
add_subdirectory(Engine/Src)
add_subdirectory(IpDrv)

if(NOT ANDROID)
    add_subdirectory(WinDrv)
endif()

add_subdirectory(UCC/Src)
add_subdirectory(GalaxyLib)
add_subdirectory(NullAudio/Src)
add_subdirectory(Fire/Src)
add_subdirectory(Editor/Src)
add_subdirectory(OpenGLDrv/Src)
add_subdirectory(UWeb/Src)
add_subdirectory(dnAI/src)

# CannibalEd
if(NOT ANDROID)
    add_subdirectory(Cannibal)
    add_subdirectory(CblMacEd)
    add_subdirectory(Imp3DS)
    add_subdirectory(ImpBP2)
    add_subdirectory(ImpGMA)
    add_subdirectory(ImpLWO)
    add_subdirectory(ImpMDX)
    add_subdirectory(ImpRaziel)
endif()
