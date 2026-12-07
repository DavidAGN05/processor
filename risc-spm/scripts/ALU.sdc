
set_time_unit -nanoseconds
set_load_unit -femtofarads

#------------------------------
# SDC Constants
#------------------------------
set CLK_P 10;

#------------------------------
# Clock Definitions
#------------------------------
# ALU is purely combinational (no clk/rst ports), so CKP is a virtual clock:
# no source port. It only serves as the reference for the input/output delays,
# which time the in -> ALU logic -> out (I2O) path against the clock period.
create_clock -name CKP -period $CLK_P

#------------------------------
# Clock Properties
#------------------------------
# POSTPLACE must be set in Innovus after placement and in Tempus/Voltus before loading SDC file
# (no clk/rst ports: set_ideal_network / set_propagated_clock do not apply)

if {![info exists POSTPLACE]} {
  set setupUncty     [expr 0.2 * $CLK_P]
  set holdUncty      [expr 0.1 * $CLK_P]
  set_clock_transition [expr 0.01*$CLK_P] [all_clocks]
} else {
  set setupUncty    0.1
  set holdUncty     0.05
}

# Set intra-clock uncertainty
set_clock_uncertainty  -setup $setupUncty  [all_clocks]
set_clock_uncertainty  -hold  $holdUncty   [all_clocks]

#------------------------------
# Path Exceptions
#------------------------------
# none (no rst port)

#------------------------------
# IO Timing Constraints
#------------------------------
set_driving_cell -cell INVX1 [all_inputs]
set_input_delay [expr 0.25*$CLK_P] [all_inputs] -clock CKP

#get_db [get_db [get_db lib_cells *INVX4] .lib_pins *A*] .capacitance
set_load 1.5 [all_outputs]
set_output_delay [expr 0.25*$CLK_P] [all_outputs] -clock CKP
