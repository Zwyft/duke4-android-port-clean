project(GlideDrv)

add_library(GlideDrv SHARED "UnGlide.cpp")

set_property(TARGET GlideDrv PROPERTY FOLDER "UnrealEngine")

target_include_directories(GlideDrv PRIVATE
	../../Cannibal
	../../Core/Inc
    ../../Engine/Inc
    ../../Engine/Src
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(GlideDrv PRIVATE
    "UNICODE"
	"_UNICODE"
)

target_link_libraries(GlideDrv PRIVATE
    glide2x
    Engine
)