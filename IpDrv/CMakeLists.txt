project(IpDrv C CXX)

file(GLOB HEADERS Inc/*.h)
source_group("Header Files" FILES ${HEADERS})

file(GLOB SOURCES Src/*.cpp Src/*.c)
source_group("Source Files" FILES ${SOURCES})

# Excluded Items
list(REMOVE_ITEM SOURCES
	${CMAKE_CURRENT_SOURCE_DIR}/Src/IpDrv.cpp
)

add_library(IpDrv STATIC ${HEADERS} ${SOURCES})

set_property(TARGET IpDrv PROPERTY FOLDER "UnrealEngine")

target_compile_definitions(IpDrv PRIVATE
    "_UNICODE"
	"UNICODE"
    "CORE_API=__declspec(dllexport)"
    "ENGINE_API=__declspec(dllexport)"
    "RENDER_API=__declspec(dllexport)"
    "WINDOW_API=__declspec(dllexport)"
    "WINDRV_API=__declspec(dllexport)"
    "IPDRV_API=__declspec(dllexport)"
)

target_include_directories(IpDrv PUBLIC Inc)

target_include_directories(IpDrv PRIVATE
	Src
	Inc
	../Core/Inc
    ../WinDrv/Inc
    ../Window/Inc
    ../Engine/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)
