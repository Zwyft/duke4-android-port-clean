project(Imp3DS)

add_library(Imp3DS SHARED "Imp3DS.cpp")

set_property(TARGET Imp3DS PROPERTY FOLDER "DukeForever//CannibalEd")

set_target_properties(Imp3DS PROPERTIES OUTPUT_NAME Imp3DS SUFFIX ".p")

target_include_directories(Imp3DS PRIVATE
	../../Cannibal
	../../Core/Inc
    ${CMAKE_CURRENT_SOURCE_DIR}
)

target_compile_definitions(Imp3DS PRIVATE
	IMP3DS_EXPORTS
	KRN_DLL
	_MBCS
)

target_link_libraries(Imp3DS PRIVATE
	Cannibal
	odbc32
	odbccp32
)