# Vivado batch build for the Digilent Arty A7-100 (not used for the demo).
#   vivado -mode batch -source scripts/build_arty.tcl
set root [file normalize [file join [file dirname [info script]] ..]]
set out     [file join $root build fpga_arty]
set reports [file join $root fpga reports]
file mkdir $out $reports
create_project pwm_arty_a7_demo $out -part xc7a100tcsg324-1 -force
add_files [glob -directory [file join $root rtl] *.v amine/*.v karim/*.v]
add_files [file join $root fpga arty pwm_arty_a7_demo.v]
add_files -fileset constrs_1 [file join $root constraints arty_a7_100.xdc]
set_property top pwm_arty_a7_demo [current_fileset]
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
if {[get_property STATUS [get_runs impl_1]] ne "write_bitstream Complete!"} {
    error "FPGA implementation failed. See the implementation run log."
}
open_run impl_1
report_timing_summary -file [file join $reports arty_timing_summary.rpt]
report_utilization    -file [file join $reports arty_utilization.rpt]
