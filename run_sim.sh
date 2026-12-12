#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
rtl=(rtl/amine/*.v rtl/karim/*.v rtl/pwm_master_controller.v)
for top in tb_amine_datapath tb_karim_control tb_pwm_master_controller; do
    iverilog -g2012 -Wall -s "$top" -o "build/$top" "${rtl[@]}" "tb/$top.sv"
    (cd build && vvp "$top" "$@")
done
