#!/usr/bin/env bash
# Maps the controller to the IHP SG13G2 standard cells and runs the integration test on the result.
# Functional test only: no delays, no pads. Needs Yosys, Icarus Verilog and the PDK, for example
# inside the IIC-OSIC-TOOLS container:   bash scripts/gate_test_ihp.sh [PDK folder]
set -euo pipefail
cd "$(dirname "$0")/.."
pdk=${1:-/foss/pdks/ihp-sg13g2}/libs.ref/sg13g2_stdcell
lib=$pdk/lib/sg13g2_stdcell_slow_1p08V_125C.lib
out=${OUT:-build}; mkdir -p "$out"
yosys -q -l "$out/ihp_synth.log" -p "
    read_liberty -lib $lib
    read_verilog rtl/amine/*.v rtl/karim/*.v rtl/pwm_master_controller.v
    synth -top pwm_master_controller -flatten
    dfflibmap -liberty $lib
    abc -liberty $lib -D 5000
    hilomap -hicell sg13g2_tiehi L_HI -locell sg13g2_tielo L_LO
    opt_clean -purge
    check -mapped -assert
    stat -liberty $lib
    write_verilog -noattr $out/pwm_ihp_netlist.v" > /dev/null
grep -E "sg13g2_dfr|Chip area" "$out/ihp_synth.log"
iverilog -g2012 -gno-specify -s tb_pwm_master_controller -o "$out/tb_ihp" "$out/pwm_ihp_netlist.v" \
    "$pdk/verilog/sg13g2_udp.v" "$pdk/verilog/sg13g2_stdcell.v" tb/tb_pwm_master_controller.sv 2>/dev/null
(cd "$out" && vvp tb_ihp | tee ihp_sim.log)
grep -q '^PASS' "$out/ihp_sim.log"
