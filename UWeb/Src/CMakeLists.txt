project(UWeb)

set(Inc
    "UWebPrivate.h"
)
source_group("Inc" FILES ${Inc})

set(Src
    "UWeb.cpp"
    "WebServer.cpp"
)
source_group("Src" FILES ${Src})

add_library(UWeb SHARED ${Inc} ${Src})

set_property(TARGET UWeb PROPERTY FOLDER "UnrealEngine")

target_include_directories(UWeb PRIVATE
	../../Engine/Inc
	../../Engine/Src
	../../Core/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(UWeb PRIVATE
	"_UNICODE"
	"UNICODE"
	"UWEB_EXPORTS"
    "UWEB_API=__declspec(dllexport)"
)

target_link_libraries(UWeb PRIVATE
    Engine
)