# Initial SDC for the PWM full-chip wrapper.
# CLOCK_PERIOD=10 ns is a provisional 100 MHz target based on the FPGA demo.
# Confirm the ASIC clock and external I/O timing requirements before closure.

current_design $::env(DESIGN_NAME)
set_units -time ns

set clock_port __VIRTUAL_CLK__
if { [info exists ::env(CLOCK_PORT)] } {
    set port_count [llength $::env(CLOCK_PORT)]
    if { $port_count > 0 } {
        set ::clock_port [lindex $::env(CLOCK_PORT) 0]
    }
}

if { $::env(CLOCK_PORT) == $::env(CLOCK_NET) } {
    set port_args [get_ports $clock_port]
} else {
    set port_args [get_pins [lindex $::env(CLOCK_NET) 0]]
}
create_clock {*}$port_args -name $clock_port -period $::env(CLOCK_PERIOD)

set input_delay_value  [expr $::env(CLOCK_PERIOD) * $::env(IO_DELAY_CONSTRAINT) / 100]
set output_delay_value [expr $::env(CLOCK_PERIOD) * $::env(IO_DELAY_CONSTRAINT) / 100]

set_max_fanout $::env(MAX_FANOUT_CONSTRAINT) [current_design]
if { [info exists ::env(MAX_TRANSITION_CONSTRAINT)] } {
    set_max_transition $::env(MAX_TRANSITION_CONSTRAINT) [current_design]
}
if { [info exists ::env(MAX_CAPACITANCE_CONSTRAINT)] } {
    set_max_capacitance $::env(MAX_CAPACITANCE_CONSTRAINT) [current_design]
}

set clocks [get_clocks $clock_port]

# Parallel input bus. Reset is excluded because it is asynchronous.
set input_ports [get_ports {input_PAD[*]}]
set_input_delay -min 0 -clock $clocks $input_ports
set_input_delay -max $input_delay_value -clock $clocks $input_ports
set_false_path -from [get_ports rst_n_PAD]

# Parallel output bus.
set output_ports [get_ports {output_PAD[*]}]
set_output_delay $output_delay_value -clock $clocks $output_ports

set cap_load [expr $::env(OUTPUT_CAP_LOAD) / 1000.0]
set_load $cap_load [all_outputs]

set_clock_uncertainty $::env(CLOCK_UNCERTAINTY_CONSTRAINT) $clocks
set_clock_transition $::env(CLOCK_TRANSITION_CONSTRAINT) $clocks

set_timing_derate -early [expr 1 - ($::env(TIME_DERATING_CONSTRAINT) / 100.0)]
set_timing_derate -late  [expr 1 + ($::env(TIME_DERATING_CONSTRAINT) / 100.0)]

if { [info exists ::env(OPENLANE_SDC_IDEAL_CLOCKS)] && $::env(OPENLANE_SDC_IDEAL_CLOCKS) } {
    unset_propagated_clock [all_clocks]
} else {
    set_propagated_clock [all_clocks]
}
