# Runs the three controller testbenches to their end in the Vivado simulator.
#   vivado -mode batch -source scripts/sim_vivado.tcl -log sim/xsim_console.txt -nojournal
#   vivado -mode batch -source scripts/sim_vivado.tcl -tclargs tb_amine_datapath
# Each testbench prints one PASS line. tb_karim_control and tb_pwm_master_controller also
# write a VCD file in build/vivado_sim/pwm_sim.sim/sim_1/behav/xsim/.
#
# In the Vivado GUI, a simulation stops after a fixed time (Vivado default 1000 ns; the
# team project used 10 us). tb_amine_datapath ends at 5,954,251 ns: type "run -all" in the
# Tcl console, or its PASS line never appears.
set root [file normalize [file join [file dirname [info script]] ..]]
set out  [file join $root build vivado_sim]
set all  {tb_amine_datapath tb_karim_control tb_pwm_master_controller}
set tests [expr {[llength $argv] ? $argv : $all}]
foreach tb $tests {
    if {$tb ni $all} { error "Unknown testbench '$tb': use one of $all." }
}
file mkdir $out
create_project pwm_sim $out -part xc7s50csga324-1 -force
add_files [glob -directory [file join $root rtl] *.v amine/*.v karim/*.v]
foreach tb $all { add_files -fileset sim_1 [file join $root tb $tb.sv] }
set_property top pwm_master_controller [get_filesets sources_1]
foreach tb $tests {
    set_property top $tb [get_filesets sim_1]
    update_compile_order -fileset sim_1
    puts "=== $tb"
    launch_simulation
    run -all
    close_sim
}
puts "Done. Every testbench above must show a line starting with PASS."
