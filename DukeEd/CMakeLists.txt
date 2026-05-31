project(DukeEd CXX)

file(GLOB HEADERS Inc/*.h)
source_group("Header Files" FILES ${HEADERS})

file(GLOB SOURCES Src/*.cpp)
source_group("Source Files" FILES ${SOURCES})

file(GLOB RESOURCES Src/Res/*.rc  Src/Res/*.h  Src/Res/*.ico  Src/Res/*.bmp)
source_group("Resource Files" FILES ${RESOURCES})

add_executable(DukeEd WIN32
    ${HEADERS}
    ${RESOURCES}
    ${SOURCES}
)

set_property(TARGET DukeEd PROPERTY FOLDER "PCLaunch")

target_compile_definitions(DukeEd PRIVATE
    "_UNICODE"
	"UNICODE"
)

target_link_libraries(DukeEd PRIVATE 
    Engine 
    Editor 
    Cannibal
    $<$<BOOL:${ENABLE_BUGSLAYER}>:BugslayerUtil>
    comctl32
    winmm
)

target_link_directories(DukeEd PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})

target_include_directories(DukeEd PRIVATE
    Inc
    Src
    ../Core/Inc
    ../Editor/Inc
    ../Engine/Inc
    ../Window/Inc
)
