project(Editor CXX)

file(GLOB SOURCES *.cpp)
source_group("Source Files" FILES ${SOURCES})

file(GLOB HEADERS ../Inc/*.h *.h)
source_group("Header Files" FILES ${HEADERS})

add_library(Editor SHARED
    ${SOURCES}
    ${HEADERS}
)

set_property(TARGET Editor PROPERTY FOLDER "UnrealEngine")

target_compile_definitions(Editor PRIVATE
    "_UNICODE"
	"UNICODE"
    "EDITOR_API=__declspec(dllexport)"
)

target_link_libraries(Editor PRIVATE
    Engine
	binkw32
    $<IF:$<CONFIG:Debug>,libpng16d zlibd,libpng16 zlib>
)

add_custom_command(
	TARGET Editor
	POST_BUILD
	COMMAND ${CMAKE_COMMAND} -E  copy
		${CMAKE_SOURCE_DIR}/ThirdParty/libpng/$<IF:$<CONFIG:Debug>,debug,release>/bin/$<IF:$<CONFIG:Debug>,libpng16d.dll,libpng16.dll>
		${CMAKE_SOURCE_DIR}/../Game/System/$<IF:$<CONFIG:Debug>,libpng16d.dll,libpng16.dll>
	COMMENT "Copying libpng16.dll to game directory.\n"
)

add_custom_command(
	TARGET Editor
	POST_BUILD
	COMMAND ${CMAKE_COMMAND} -E  copy
		${CMAKE_SOURCE_DIR}/ThirdParty/libpng/$<IF:$<CONFIG:Debug>,debug,release>/bin/$<IF:$<CONFIG:Debug>,zlibd1.dll,zlib1.dll>
		${CMAKE_SOURCE_DIR}/../Game/System/$<IF:$<CONFIG:Debug>,zlibd1.dll,zlib1.dll>
	COMMENT "Copying zlib1.dll to game directory.\n"
)

target_include_directories(Editor PRIVATE
    ./
    ../Inc
    ../../Core/Inc
    ../../Engine/Inc
    ../../Window/Inc
)
