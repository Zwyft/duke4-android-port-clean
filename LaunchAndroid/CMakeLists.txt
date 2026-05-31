# LaunchAndroid CMakeLists.txt
project(LaunchAndroid CXX)

set(LAUNCH_SOURCES
    Src/LaunchAndroid.cpp
)

add_library(DukeForever SHARED ${LAUNCH_SOURCES})

target_compile_definitions(DukeForever PRIVATE
    "CORE_API="
    "ENGINE_API="
)

target_include_directories(DukeForever PRIVATE
    ../../Engine/Inc
    ../../Core/Inc
)

target_link_libraries(DukeForever PRIVATE
    Core
    Engine
    log
    android
    SDL2
)
