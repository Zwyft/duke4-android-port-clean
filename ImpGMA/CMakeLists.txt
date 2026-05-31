project(ImpGMA)

add_library(ImpGMA SHARED "ImpGMA.cpp")

set_property(TARGET ImpGMA PROPERTY FOLDER "DukeForever//CannibalEd")

set_target_properties(ImpGMA PROPERTIES OUTPUT_NAME ImpGMA SUFFIX ".p")

target_include_directories(ImpGMA PRIVATE
	../../Cannibal
	../../Core/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(ImpGMA PRIVATE
	IMPGMA_EXPORTS
	KRN_DLL
	_MBCS
)

target_link_libraries(ImpGMA PRIVATE
	Cannibal
	odbc32
	odbccp32
)