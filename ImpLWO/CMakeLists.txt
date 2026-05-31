project(ImpLWO)

add_library(ImpLWO SHARED "ImpLWO.cpp")

set_property(TARGET ImpLWO PROPERTY FOLDER "DukeForever//CannibalEd")

set_target_properties(ImpLWO PROPERTIES OUTPUT_NAME ImpLWO SUFFIX ".p")

target_include_directories(ImpLWO PRIVATE
	../../Cannibal
	../../Core/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(ImpLWO PRIVATE
	IMPLWO_EXPORTS
	KRN_DLL
	_MBCS
)

target_link_libraries(ImpLWO PRIVATE
	Cannibal
	odbc32
	odbccp32
)