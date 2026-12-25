# Vivado batch build for the RealDigital Boolean board (Spartan-7 XC7S50).
# Run from anywhere:
#   vivado -mode batch -source fpga/boolean/build.tcl                      channel 3 = servo
#   vivado -mode batch -source fpga/boolean/build.tcl -tclargs led_only    channel 3 = LD3
# This script lives in fpga/boolean/, so the repository root is two folders up.
set root [file normalize [file join [file dirname [info script]] .. ..]]
set variant [expr {[llength $argv] ? [lindex $argv 0] : "servo"}]
if {$variant eq "servo"} {
    set src [file join $root fpga boolean]
    set out [file join $root build fpga_boolean]
} elseif {$variant eq "led_only"} {
    set src [file join $root fpga boolean led_only]
    set out [file join $root build fpga_boolean_led_only]
} else {
    error "Unknown variant '$variant': use servo or led_only."
}
file mkdir $out

# Part of the Boolean board. If Vivado rejects it, check the exact name in the part list
# (the AMD page prints the package as CSGA342, which is probably a typo for CSGA324).
create_project pwm_boolean_demo $out -part xc7s50csga324-1 -force

# RTL: rtl/pwm_master_controller.v + rtl/amine/*.v + rtl/karim/*.v
add_files [glob -directory [file join $root rtl] *.v amine/*.v karim/*.v]
add_files [file join $src pwm_boolean_led_top.v]
add_files -fileset constrs_1 [file join $src boolean_pwm_led.xdc]
set_property top pwm_boolean_led_top [current_fileset]

launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
if {[get_property STATUS [get_runs impl_1]] ne "write_bitstream Complete!"} {
    error "FPGA implementation failed. See the implementation run log."
}
open_run impl_1
report_timing_summary -file [file join $out timing_summary.rpt]
report_utilization    -file [file join $out utilization.rpt]
puts "Bitstream: [file join $out pwm_boolean_demo.runs impl_1 pwm_boolean_led_top.bit]"
