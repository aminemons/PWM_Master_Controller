# Handover

State of the project on 25 December 2026.

## Deliverables

| Item | File | State |
| --- | --- | --- |
| **Report to submit** | [PWM_Report_single_column.pdf](report/PWM_Report_single_column.pdf) | Single column, as the course sheet asks. To be reviewed by each owner |
| Report, team template | [PWM_Report.pdf](report/PWM_Report.pdf) | Same text in two columns |
| Slides | [PWM_Slides.pdf](slides/PWM_Slides.pdf) | 13 slides, speaker shown on each; [speaker notes](slides/SPEAKER_NOTES.md) |
| RTL and tests | `rtl/`, `tb/`, `run_sim.sh` | All tests pass |
| FPGA demo | `fpga/boolean/` | Demo with the LED version, which was seen on the board. The servo version is only simulated |
| ASIC | PR 1, branch `asic/ihp-sg13g2-fullchip-prep` | Flow completes, signoff open |

Part 1 as first written is kept in `report/part-1-latex/`.

## What each person still has to do

| Owner | Task |
| --- | --- |
| Abdelouahab | Review the changes to Part 1: tools, the constraint-file risk and the title. |
| Abdelouahab | Give Abdelfatah a management role. The evaluation gives 1 point per member for it, and the table in Section 2 shows none. The plan of 8 November had Git Manager for Abdelfatah and Designer Manager for Amine. |
| Amine | Review Section 5 and be ready to explain `pwm_channel.v`. Merge PR 1 when Abdelfatah says it is ready. |
| Karim | Review Section 6, which was written from the code, and check the spelling of the name on the title page. |
| Omar | Review Sections 7 and 8. Add the full name. Build the LED version, export its utilization and timing reports, and fill in [MEASUREMENTS.md](fpga/boolean/MEASUREMENTS.md). |
| Abdelfatah | Review Section 9. Update the branch READMEs, which still say that the flow was not run. Confirm with the path report that the 8 failing setup paths are on the read bus (`addr` to `rdata`), then relax the constraint or agree on a registered `rdata`. Then look at the Magic reports. |

## Rebuild

```bash
bash run_sim.sh                                   # all RTL tests
mkdir -p build && yosys -s synth.ys               # generic netlist
vivado -mode batch -source fpga/boolean/build.tcl -tclargs led_only # demo bitstream
make -C report && make -C report single           # both reports
make -C slides                                    # slides
```

Tested with Icarus Verilog 12.0, Yosys 0.52 and MiKTeX. The Vivado command was not run for this handover; the script was only checked outside Vivado.

## Demo

1. All switches off, press BTN0: only LD4 is lit.
2. Raise SW0 to SW3: LD0 gets brighter and LD4 dimmer. All four on: LD0 full, LD4 off.
3. SW4 to SW7 change only LD1, SW8 to SW11 only LD2.
4. SW12 to SW15 change LD3 (LED version) or the servo angle (servo version).

## Known limits

- **Demo wrapper.** If a switch moves again within a 4-cycle (40 ns) window during an update, one LED keeps its old value until the next change. Reproduced in simulation. Fix, also simulated: move `sw_prev <= sw_s2;` from `S_EN` to `S_D0`. It is not applied, so that the source stays equal to the demonstrated version.
- **No shadow registers.** A write during a frame acts at once. Disable the controller before a new configuration.
- **Dead-time 0** switches both outputs on the same edge. Do not use it with a power stage.
- **Resource numbers** in the report are Yosys estimates, not Vivado results.
- **ASIC numbers** come from the documents in PR 1. They were not rerun for the report.

## Likely questions

- **Why a clock enable and not a divided clock?** One clock domain: no crossings and one clock tree.
- **Why is center-aligned mode at half the frequency?** The counter goes up and down, so a frame lasts 2P ticks.
- **What happens if DUTY is larger than PERIOD?** The output stays at 1.
- **Is the dead-time counted in ticks?** No, in clock cycles, so it does not depend on the prescaler.
- **Why does LD4 not reach full complement brightness?** Each output loses the 100 ns dead-time from every frame, which is not visible at 1 kHz.
- **Can the chip be fabricated?** Not yet. LVS passes, but setup timing on I/O paths and some DRC reports are open.
