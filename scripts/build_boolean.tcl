# Vivado batch build for the RealDigital Boolean board (Spartan-7 XC7S50).
# Run from anywhere:
#   vivado -mode batch -source scripts/build_boolean.tcl                      channel 3 = servo
#   vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only    channel 3 = LD3 (demo)
# The project goes to build/, the utilization and timing reports to fpga/reports/.
set root [file normalize [file join [file dirname [info script]] ..]]
set variant [expr {[llength $argv] ? [lindex $argv 0] : "servo"}]
if {$variant eq "servo"} {
    set wrapper [file join $root fpga boolean pwm_boolean_led_top.v]
    set xdc     [file join $root constraints boolean_servo.xdc]
} elseif {$variant eq "led_only"} {
    set wrapper [file join $root fpga boolean led_only pwm_boolean_led_top.v]
    set xdc     [file join $root constraints boolean_led.xdc]
} else {
    error "Unknown variant '$variant': use servo or led_only."
}
set out     [file join $root build fpga_boolean_$variant]
set reports [file join $root fpga reports]
file mkdir $out $reports

# Part of the Boolean board. If Vivado rejects it, check the exact name in the part list
# (the AMD page prints the package as CSGA342, which is probably a typo for CSGA324).
create_project pwm_boolean_demo $out -part xc7s50csga324-1 -force

# RTL: rtl/pwm_master_controller.v + rtl/amine/*.v + rtl/karim/*.v
add_files [glob -directory [file join $root rtl] *.v amine/*.v karim/*.v]
add_files $wrapper
add_files -fileset constrs_1 $xdc
set_property top pwm_boolean_led_top [current_fileset]

launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
if {[get_property STATUS [get_runs impl_1]] ne "write_bitstream Complete!"} {
    error "FPGA implementation failed. See the implementation run log."
}
open_run impl_1
report_timing_summary -file [file join $reports boolean_${variant}_timing_summary.rpt]
report_utilization    -file [file join $reports boolean_${variant}_utilization.rpt]
puts "Bitstream: [file join $out pwm_boolean_demo.runs impl_1 pwm_boolean_led_top.bit]"
puts "Reports:   $reports"
