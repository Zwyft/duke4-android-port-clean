project(Window C CXX)

file(GLOB SOURCES Src/*.cpp Src/*.c)
source_group("Source Files" FILES ${SOURCES})

file(GLOB RESOURCES ../Engine/Src/Res/*.ico ../Engine/Src/Res/*.bmp Src/Res/*.rc Src/Res/*.h)
source_group("Resource Files" FILES ${RESOURCES})

add_library(Window STATIC ${SOURCES} ${RESOURCES})

set_property(TARGET Window PROPERTY FOLDER "UnrealEngine")

target_compile_definitions(Window PRIVATE
    "_UNICODE"
	"UNICODE"
    "CORE_API=__declspec(dllexport)"
    "ENGINE_API=__declspec(dllexport)"
    "RENDER_API=__declspec(dllexport)"
    "WINDOW_API=__declspec(dllexport)"
    "WINDRV_API=__declspec(dllexport)"
    "IPDRV_API=__declspec(dllexport)"
)

target_include_directories(Window PUBLIC Inc)

target_include_directories(Window PRIVATE
	Src
	Inc
	../Core/Inc
	../WinDrv/Inc
	../Engine/Inc
	../Engine/Src
	../IpDrv/Src
	${CMAKE_CURRENT_SOURCE_DIR}
)