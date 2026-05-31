project(ImpBP2)

add_library(ImpBP2 SHARED "ImpBP2.cpp")

set_property(TARGET ImpBP2 PROPERTY FOLDER "DukeForever//CannibalEd")

set_target_properties(ImpBP2 PROPERTIES OUTPUT_NAME ImpBP2 SUFFIX ".p")

target_include_directories(ImpBP2 PRIVATE
	../../Cannibal
	../../Core/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(ImpBP2 PRIVATE
	IMPBP2_EXPORTS
	KRN_DLL
	_MBCS
)

target_link_libraries(ImpBP2 PRIVATE
	Cannibal
	odbc32
	odbccp32
)