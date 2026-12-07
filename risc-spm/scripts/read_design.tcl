set SRC_PATH  "../../../source/design"
set DSN_PATH  $SRC_PATH/$DESIGN

# Let `include "X.v" resolve against the design's own source folder
set_db init_hdl_search_path [list $DSN_PATH]

# If the folder has <DESIGN>.v, read only that file: its `include lines pull in
# the sub-modules (e.g. Processing_Unit.v includes ALU.v). Reading every .v as
# well would define those modules twice. A leaf module such as ALU.v has no
# includes, so this reads just ALU.v.
if {[file exists $DSN_PATH/$DESIGN.v]} {
   set MAIN_SV_FILES [list $DSN_PATH/$DESIGN.v]
} elseif {[file exists $DSN_PATH/$DESIGN.sv]} {
   set MAIN_SV_FILES [list $DSN_PATH/$DESIGN.sv]
} else {
   set MAIN_SV_FILES [glob $DSN_PATH/*.*v]
}

# Optional SystemVerilog packages (read first)
set PKG_SV_FILES [glob -nocomplain $SRC_PATH/*/*pkg*]
if {[llength $PKG_SV_FILES]} {
   set MAIN_SV_FILES [concat $PKG_SV_FILES $MAIN_SV_FILES]
}

puts "Reading HDL files: $MAIN_SV_FILES"

foreach file $MAIN_SV_FILES {
   read_hdl -language sv  $file
}
