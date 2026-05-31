project(Fire CXX ASM_MASM)

file(GLOB HEADERS *.h)
source_group("Header Files" FILES ${HEADERS})

file(GLOB SOURCES *.cpp *.asm)
source_group("Source Files" FILES ${SOURCES})

add_library(Fire SHARED ${HEADERS} ${SOURCES})

set_property(TARGET Fire PROPERTY FOLDER "UnrealEngine")

target_compile_definitions(Fire PRIVATE
    "_UNICODE"
	"UNICODE"
)

target_link_libraries(Fire PRIVATE
    Engine
)

target_include_directories(Fire PRIVATE
    ../../Core/Inc
    ../../Engine/Inc
)
