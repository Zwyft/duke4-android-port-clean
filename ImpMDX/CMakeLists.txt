project(ImpMDX)

file(GLOB SOURCES *.cpp)
source_group("Source Files" FILES ${SOURCES})

file(GLOB HEADERS *.h)
source_group("Header Files" FILES ${HEADERS})

file(GLOB RESOURCES Res/*.rc Res/*.h)
source_group("Resource Files" FILES ${RESOURCES})

add_library(ImpMDX SHARED ${RESOURCES} ${HEADERS} ${SOURCES})

set_property(TARGET ImpMDX PROPERTY FOLDER "DukeForever//CannibalEd")

set_target_properties(ImpMDX PROPERTIES OUTPUT_NAME ImpMDX SUFFIX ".p")

target_include_directories(ImpMDX PRIVATE
	../../Cannibal
	../../Core/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(ImpMDX PRIVATE
	IMPMDX_EXPORTS
	KRN_DLL
	_MBCS
)

target_link_libraries(ImpMDX PRIVATE
	Cannibal
	odbc32
	odbccp32
)