project(GalaxyLib C ASM_MASM)

string(APPEND CMAKE_ASM_MASM_FLAGS " /Cp /Cx")

file(GLOB HEADERS *.h Hdr/*.h)
source_group("Header Files" FILES ${HEADERS})

file(GLOB SOURCES *.c *.asm)
source_group("Source Files" FILES ${SOURCES})

# Excluded Items
list(REMOVE_ITEM SOURCES
	${CMAKE_CURRENT_SOURCE_DIR}/Sbs.asm
)

# Excluded Items
list(REMOVE_ITEM SOURCES
	${CMAKE_CURRENT_SOURCE_DIR}/eax.c
	${CMAKE_CURRENT_SOURCE_DIR}/HUFFDEC.C
)

add_library(GalaxyLib STATIC ${HEADERS} ${SOURCES})

set_property(TARGET GalaxyLib PROPERTY FOLDER "UnrealEngine")

target_include_directories(GalaxyLib PRIVATE Hdr)