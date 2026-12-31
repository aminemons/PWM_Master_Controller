# Board measurements

Expected values come from the register settings and agree with the wrapper simulation. Fill in the last column on the board, then add the values to Section 8 of the report.

Build: `vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only`

| Switches | Quantity | Expected | Measured |
| --- | --- | --- | --- |
| SW3 only | LD0 period | 960 µs (1.042 kHz) | |
| SW3 only | LD0 high time | 511.9 µs | |
| SW3 only | LD4 high time | 447.9 µs | |
| SW3 only | both low, at each transition | 100 ns | |
| SW7 only | LD1 high time | 512.0 µs | |
| SW0 to SW3 | LD0 / LD4 | always on / always off | |
| all off | LD0 / LD4 | always off / always on | |

Servo version (build without `-tclargs`), pin M14: period 20.00 ms, pulse 1.000 ms with SW15 to SW12 off and 1.960 ms with all four on.

The 100 ns dead-time is 10 clock cycles, so an ILA on `dbg_pwm` clocked at 100 MHz can measure it. The signal is already marked for debug in the wrapper; the ILA core itself must be added in Vivado.

From the Vivado reports in [`fpga/reports/`](reports/README.md), also record:

| Report | Value |
| --- | --- |
| LUT / flip-flops (`boolean_led_only_utilization.rpt`) | |
| Worst setup slack, WNS (`boolean_led_only_timing_summary.rpt`) | |
| Worst hold slack, WHS (`boolean_led_only_timing_summary.rpt`) | |
| Vivado version | |
