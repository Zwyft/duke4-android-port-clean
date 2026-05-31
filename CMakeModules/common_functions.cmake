function(add_uscript_project Projects Folder)
	set(UCC_COMMAND)

	project(${Projects})

	file(GLOB ${Projects}_USCRIPTS ${Folder}/Classes/*.uc)
	source_group("UnrealScript Files" FILES ${${Projects}_USCRIPTS})

	foreach(UScripts ${${Projects}_USCRIPTS})
		list(APPEND UCC_COMMAND
		${CMAKE_RUNTIME_OUTPUT_DIRECTORY}/UCC.exe conform ${UScripts} ${CMAKE_SOURCE_DIR}/dnMultiplayer/Classes/conform_dummy.u)
	endforeach()

	add_custom_command(OUTPUT ${${Projects}_USCRIPTS} DEPENDS UCC COMMAND ${UCC_COMMAND} COMMENT "Rebuilding all .u packages..." VERBATIM)
	add_custom_target(${Projects} SOURCES ${${Projects}_USCRIPTS})
	set_property(TARGET ${Projects} PROPERTY FOLDER "UnrealScripts")
endfunction()