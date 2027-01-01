#!/usr/bin/env bash
# Runs the integration test through the full chip top of the ASIC: pads, reset synchronizer, controller.
# Functional test only: no delays. Needs the files of asic/ihp_sg13g2/src, Icarus Verilog and the PDK,
# for example inside the IIC-OSIC-TOOLS container:   bash scripts/chip_top_test.sh [PDK folder]
set -euo pipefail
cd "$(dirname "$0")/.."
pads=${1:-/foss/pdks/ihp-sg13g2}/libs.ref/sg13g2_io/verilog/sg13g2_io.v
src=asic/ihp_sg13g2/src
out=${OUT:-build}; mkdir -p "$out"
# The testbench drives this adapter, which connects the same signals to the pads of chip_top.
cat > "$out/chip_adapter.sv" <<'V'
`timescale 1ns/1ps
module chip_adapter (
    input clk, rst_n, we, input [3:0] addr, input [15:0] wdata,
    output [15:0] rdata, output [3:0] pwm_out, output pwm0_n
);
    wire clk_pad = clk, rst_pad = rst_n;
    wire [20:0] in_pad = {wdata, addr, we}, out_pad;
    chip_top chip (.clk_PAD(clk_pad), .rst_n_PAD(rst_pad), .input_PAD(in_pad), .output_PAD(out_pad));
    assign {pwm0_n, pwm_out, rdata} = out_pad;
endmodule
V
sed 's/pwm_master_controller dut(/chip_adapter dut(/' tb/tb_pwm_master_controller.sv > "$out/tb_chip.sv"
iverilog -g2012 -gno-specify -DPAD_sg13g2_io -s tb_pwm_master_controller -o "$out/tb_chip" \
    "$out/tb_chip.sv" "$out/chip_adapter.sv" "$src"/*.sv rtl/amine/*.v rtl/karim/*.v rtl/pwm_master_controller.v "$pads" 2>/dev/null
(cd "$out" && vvp tb_chip | tee chip_sim.log)
grep -q '^PASS' "$out/chip_sim.log"
