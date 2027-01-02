# Board signals

Values from simulation: `tb/tb_boolean_timing.sv` reads the pins of the LED version of the wrapper.

| Switches | Quantity | Simulated |
| --- | --- | --- |
| SW3 only | LD0 period | 960.000 µs (1.042 kHz) |
| SW3 only | LD0 high time | 511.900 µs |
| SW3 only | LD4 high time | 447.900 µs |
| SW3 only | both low, at each transition | 100 ns |
| SW7 only | LD1 high time | 512.000 µs |
| SW0 to SW3 | LD0 / LD4 | always on / always off |
| all off | LD0 / LD4 | always off / always on |

Servo version (build without `-tclargs`), pin M14, simulated: period 20.00 ms, pulse 1.000 ms with SW15 to SW12 off and 1.960 ms with all four on.

## Vivado implementation

Servo version, Vivado 2026.1, after routing. Reports in [`fpga/reports/`](reports/README.md).

| Quantity | Value |
| --- | --- |
| LUTs / flip-flops | 486 (1.49 %) / 297 (0.46 %) |
| Worst setup slack, WNS | +1.537 ns at 100 MHz |
| Worst hold slack, WHS | +0.175 ns |
