project(CblMacEd CXX)

set(Resource_Files
	"Res/CblMacEd.ico"
	"Res/CblMacEd.h"
    "Res/CblMacEd.rc"
)
source_group("Resource Files" FILES ${Resource_Files})

set(Sources
    "CblMacEd.cpp"
)
source_group("Sources" FILES ${Sources})

add_executable(CblMacEd WIN32 ${Sources} ${Resource_Files})

set_property(TARGET CblMacEd PROPERTY FOLDER "DukeForever//CannibalEd")

target_link_libraries(CblMacEd PRIVATE
    Cannibal
	comctl32
)

target_compile_definitions(CblMacEd PRIVATE
    KRN_DLL
)