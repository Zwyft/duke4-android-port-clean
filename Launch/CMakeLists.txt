project(DukeForever C CXX)

file(GLOB HEADERS Src/*.h)
source_group("Header Files" FILES ${HEADERS})

file(GLOB SOURCES Src/*.cpp)
source_group("Source Files" FILES ${SOURCES})

file(GLOB RESOURCES Src/Res/*.rc  Src/Res/*.h  Src/Res/*.ico  Src/Res/*.bmp)
source_group("Resource Files" FILES ${RESOURCES})

add_executable(DukeForever WIN32 ${HEADERS} ${SOURCES} ${RESOURCES})

set_property(TARGET DukeForever PROPERTY FOLDER "PCLaunch")

target_include_directories(DukeForever PRIVATE
    ../Window/Inc
    ../Core/Inc
    ../Engine/Inc
)

target_compile_definitions(DukeForever PRIVATE
    "_UNICODE" "UNICODE"
)

target_link_libraries(DukeForever PRIVATE 
    Engine
    $<$<BOOL:${ENABLE_BUGSLAYER}>:BugslayerUtil>
    Comctl32
)