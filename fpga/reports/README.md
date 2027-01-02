# Vivado reports

Full explanation, 2 pages: [FPGA_Implementation.pdf](../../docs/report/FPGA_Implementation.pdf).

Implementation of the servo version of the Boolean wrapper, after routing. Vivado 2026.1, device xc7s50csga324-1, 31 December 2026.

| Result | Value | Report |
| --- | --- | --- |
| LUTs | 486 of 32,600 (1.49 %) | [utilization](boolean_servo_utilization.rpt) |
| Flip-flops | 297 of 65,200 (0.46 %), no latch | utilization |
| Block RAM, DSP | 0 | utilization |
| Worst setup slack (WNS) | +1.537 ns at 100 MHz | [timing summary](boolean_servo_timing_summary.rpt) |
| Worst hold slack (WHS) | +0.175 ns | timing summary |
| Failing paths | 0 | timing summary |

- The critical path goes from the PERIOD0 register to the counter of channel 0: 8.43 ns, of which 3.48 ns in logic and 4.95 ns in routing.
- The servo version is recognized by its six output pins: five LEDs and the servo. The LED version has five.
- Vivado warns that the switches and the LEDs have no input or output delay. The switches are synchronized by two flip-flops, and the LEDs need no timing.

To build again and write new reports here:

```bash
vivado -mode batch -source scripts/build_boolean.tcl                    # servo version
vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only  # LED version
```
