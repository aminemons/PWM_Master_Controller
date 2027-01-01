#!/usr/bin/env bash
# Runs every self-checking testbench in parallel. Fails if any of them fails.
#   bash run_sim.sh            all tests (about one minute)
#   bash run_sim.sh +waves     also write build/pwm_amine.vcd (about 72 MiB)
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
rtl=(rtl/amine/*.v rtl/karim/*.v rtl/pwm_master_controller.v)
board=fpga/boolean

for top in tb_amine_datapath tb_karim_control tb_pwm_master_controller; do
    iverilog -g2012 -Wall -s "$top" -o "build/$top" "${rtl[@]}" "tb/$top.sv"
done
iverilog -g2012 -Wall -s tb_boolean_led_top -o build/tb_board_servo \
    "${rtl[@]}" "$board/pwm_boolean_led_top.v" tb/tb_boolean_led_top.sv
iverilog -g2012 -Wall -DLED_ONLY -s tb_boolean_led_top -o build/tb_board_led \
    "${rtl[@]}" "$board/led_only/pwm_boolean_led_top.v" tb/tb_boolean_led_top.sv
iverilog -g2012 -Wall -s tb_boolean_timing -o build/tb_board_timing \
    "${rtl[@]}" "$board/led_only/pwm_boolean_led_top.v" tb/tb_boolean_timing.sv

pids=(); names=()
run() { # run <log name> <binary> [plusargs]
    local name=$1; shift
    (cd build && vvp "$@" > "$name.log" 2>&1) &
    pids+=($!); names+=("$name")
}
run tb_amine_datapath        tb_amine_datapath "$@"
run tb_karim_control         tb_karim_control
run tb_pwm_master_controller tb_pwm_master_controller
run tb_board_led             tb_board_led
run tb_board_servo           tb_board_servo
run tb_board_timing          tb_board_timing
for n in 0 6 15; do run "tb_servo_$n" tb_board_servo "+servo=$n"; done

status=0
for i in "${!pids[@]}"; do
    if wait "${pids[$i]}" && grep -q '^PASS' "build/${names[$i]}.log"; then
        grep '^PASS' "build/${names[$i]}.log"
    else
        echo "FAIL ${names[$i]}"; cat "build/${names[$i]}.log"; status=1
    fi
done
exit $status
