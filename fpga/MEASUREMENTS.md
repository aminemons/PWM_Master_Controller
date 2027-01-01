# Board measurements

`Simulated` comes from `tb/tb_boolean_timing.sv`, which measures the LED version of the wrapper at its pins. Fill in the last column on the board, then add the values to Section 8 of the report.

Build: `vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only`

| Switches | Quantity | Simulated | Measured |
| --- | --- | --- | --- |
| SW3 only | LD0 period | 960.000 µs (1.042 kHz) | |
| SW3 only | LD0 high time | 511.900 µs | |
| SW3 only | LD4 high time | 447.900 µs | |
| SW3 only | both low, at each transition | 100 ns | |
| SW7 only | LD1 high time | 512.000 µs | |
| SW0 to SW3 | LD0 / LD4 | always on / always off | |
| all off | LD0 / LD4 | always off / always on | |

Servo version (build without `-tclargs`), pin M14, simulated: period 20.00 ms, pulse 1.000 ms with SW15 to SW12 off and 1.960 ms with all four on.

The 100 ns dead-time is 10 clock cycles, so an ILA on `dbg_pwm` clocked at 100 MHz can measure it. The signal is already marked for debug in the wrapper; the ILA core itself must be added in Vivado.

## Vivado implementation

Servo version, Vivado 2026.1, after routing. Reports in [`fpga/reports/`](reports/README.md).

| Quantity | Value |
| --- | --- |
| LUTs / flip-flops | 486 (1.49 %) / 297 (0.46 %) |
| Worst setup slack, WNS | +1.537 ns at 100 MHz |
| Worst hold slack, WHS | +0.175 ns |
