project(ImpRaziel CXX)

add_library(ImpRaziel SHARED "ImpRaziel.cpp")

set_property(TARGET ImpRaziel PROPERTY FOLDER "DukeForever//CannibalEd")

set_target_properties(ImpRaziel PROPERTIES SUFFIX ".p")

target_link_libraries(ImpRaziel PRIVATE
	Cannibal
	assimp-vc143-mt
	odbc32
	odbccp32
)

add_custom_command(
	TARGET ImpRaziel
	POST_BUILD
	COMMAND ${CMAKE_COMMAND} -E  copy
		${CMAKE_SOURCE_DIR}/ThirdParty/Assimp/Bin/assimp-vc143-mt.dll
		${CMAKE_SOURCE_DIR}/../Game/System/assimp-vc143-mt.dll
	COMMENT "Copying assimp-vc143-mt.dll to game directory.\n"
)

target_compile_definitions(ImpRaziel PRIVATE
	KRN_DLL
	KRN_NOPLACEMENTNEW
)