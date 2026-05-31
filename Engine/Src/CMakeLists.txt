# Engine CMakeLists.txt
project(Engine C CXX)

file(GLOB HEADERS ../Inc/*.h)
source_group("Header Files" FILES ${HEADERS})

file(GLOB SOURCES *.cpp *.c)
source_group("Source Files" FILES ${SOURCES})

# Excluded Items
list(REMOVE_ITEM SOURCES
	${CMAKE_CURRENT_SOURCE_DIR}/AGeoWater.cpp
	${CMAKE_CURRENT_SOURCE_DIR}/UnTerrain.cpp
	${CMAKE_CURRENT_SOURCE_DIR}/UnRenderResource.cpp
	${CMAKE_CURRENT_SOURCE_DIR}/UnStaticMesh.cpp
	${CMAKE_CURRENT_SOURCE_DIR}/UnController.cpp
)

if(WIN32)
    file(GLOB RESOURCES Res/*.rc  Res/*.h  Res/*.ico  Res/*.bmp)
    source_group("Resource Files" FILES ${RESOURCES})
else()
    set(RESOURCES "")
endif()

add_library(Engine SHARED ${HEADERS} ${SOURCES} ${RESOURCES} )

set_property(TARGET Engine PROPERTY FOLDER "UnrealEngine")

if(WIN32)
    target_link_options(Engine PRIVATE "/NODEFAULTLIB:LIBC")
    target_link_libraries(Engine PRIVATE
        Cannibal
        Core
        IpDrv
        Render
        Window
        WinDrv
        comctl32
        dinput8
        dxguid
        winmm
        s3tc
    )
    target_compile_definitions(Engine PRIVATE
        "_UNICODE"
        "UNICODE"
        "CORE_API=__declspec(dllexport)"
        "ENGINE_API=__declspec(dllexport)"
    )
else()
    target_link_libraries(Engine PRIVATE
        Core
        # Render # FIXME: Add back once Render is cross-platform
        # IpDrv  # FIXME: Add back once IpDrv is cross-platform
    )
    target_compile_definitions(Engine PRIVATE
        "ENGINE_API=__attribute__((visibility(\"default\")))"
        "CORE_API=__attribute__((visibility(\"default\")))"
    )
endif()

target_include_directories(Engine PRIVATE
	../../Core/Inc
    ../../IpDrv/Src
    ../../IpDrv/Inc
    ../../WinDrv/Inc
    ../../Window/Inc
    ../../Engine/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

if(WIN32)
    add_custom_command(
        TARGET Engine
        POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E  copy
            ${CMAKE_SOURCE_DIR}/ThirdParty/Bink/bin/binkw32.dll
            ${CMAKE_SOURCE_DIR}/../Game/System/binkw32.dll
        COMMENT "Copying binkw32.dll to game directory.\n"
    )

    add_custom_command(
        TARGET Engine
        POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E  copy
            ${CMAKE_SOURCE_DIR}/ThirdParty/Bink/bin/smackw32.dll
            ${CMAKE_SOURCE_DIR}/../Game/System/smackw32.dll
        COMMENT "Copying smackw32.dll to game directory.\n"
    )
endif()
