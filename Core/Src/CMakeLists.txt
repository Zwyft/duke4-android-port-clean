# Core CMakeLists.txt
project(Core CXX)

set(CORE_SOURCES
    Core.cpp
    DnExec.cpp
    mail.cpp
    UExporter.cpp
    UFactory.cpp
    UnAnsi.cpp
    UnBits.cpp
    UnCache.cpp
    UnClass.cpp
    UnCoreNet.cpp
    UnCorSc.cpp
    UnLinker.cpp
    UnMath.cpp
    UnMem.cpp
    UnMisc.cpp
    UnName.cpp
    UnObj.cpp
    UnProp.cpp
)

if(WIN32)
    list(APPEND CORE_SOURCES UnVcWin32.cpp)
elseif(ANDROID)
    list(APPEND CORE_SOURCES UnAndroid.cpp)
endif()

file(GLOB HEADERS ../Inc/*.h)

add_library(Core SHARED ${CORE_SOURCES} ${HEADERS})

set_property(TARGET Core PROPERTY FOLDER "UnrealEngine")

if(WIN32)
    target_compile_definitions(Core PRIVATE
        "_UNICODE"
        "UNICODE"
        "CORE_API=__declspec(dllexport)"
    )
else()
    target_compile_definitions(Core PRIVATE
        "CORE_API=__attribute__((visibility(\"default\")))"
    )
endif()

target_include_directories(Core PUBLIC ../Inc)

target_include_directories(Core PRIVATE
    ../../IpDrv/Src
    ../../WinDrv/Inc
    ../../Window/Inc
    ../../Engine/Inc
    ../Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

if(ANDROID)
    target_link_libraries(Core PRIVATE log android SDL2)
endif()
