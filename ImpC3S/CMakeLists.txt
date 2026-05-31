project(ImpC3S)

add_library(ImpC3S SHARED "ImpC3S.cpp")

set_property(TARGET ImpC3S PROPERTY FOLDER "CannibalEd")

set_target_properties(ImpC3S PROPERTIES OUTPUT_NAME ImpC3S SUFFIX ".p")

target_include_directories(ImpC3S PRIVATE
	../../Cannibal
	../../Core/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(ImpC3S PRIVATE
	IMPC3S_EXPORTS
	KRN_DLL
	_MBCS
)

target_link_libraries(ImpC3S PRIVATE
	Cannibal
	odbc32
	odbccp32
	c3stk
)