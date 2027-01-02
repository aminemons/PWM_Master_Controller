# Handover

State of the project on 2 January 2027.

## Deliverables

| Item | File | State |
| --- | --- | --- |
| **Report to submit** | [PWM_Report_single_column.pdf](report/PWM_Report_single_column.pdf) | 10 pages, single column, as the course sheet asks. Each owner reviews their section |
| Report, team template | [PWM_Report.pdf](report/PWM_Report.pdf) | Same text in two columns |
| Verification section by Omar | [Verification_Section_Omar.pdf](report/Verification_Section_Omar.pdf) | His text and captures are in Section 7 of the report |
| Vivado reports, explained | [FPGA_Implementation.pdf](report/FPGA_Implementation.pdf) | 2 pages: resources, timing, critical path, warnings |
| Slides | [PWM_Slides.pdf](slides/PWM_Slides.pdf) | 20 slides for 20 minutes, speaker shown on each; [speaker notes](slides/SPEAKER_NOTES.md) |
| RTL and tests | [`rtl/`](../rtl), [`tb/`](../tb), `run_sim.sh` | All tests pass |
| FPGA demo | [`fpga/boolean/`](../fpga/boolean) | The LED version was seen on the board. The servo version is only simulated |
| ASIC | [`asic/results/CAND1/`](../asic/results/CAND1/SUMMARY.md) | Final run done. The GDS is in the [v1.0-cand1 release](https://github.com/aminemons/PWM_Master_Controller/releases/tag/v1.0-cand1) |

The full ASIC report by Abdelfatah is [CAND1_ASIC_Report.pdf](../asic/ihp_sg13g2/docs/CAND1_ASIC_Report.pdf). Part 1 as first written is kept in `docs/archive/`.

## What each person still has to do

| Owner | Task |
| --- | --- |
| All | Be present on Sunday 3 January 2027, in the lecture and in the lab session: an absent member gets 0. Rehearse the slides once together, 20 minutes. |
| Omar | Review Section 8. Bring the board with the LED version loaded. If an oscilloscope is available, fill in the last column of [MEASUREMENTS.md](../fpga/MEASUREMENTS.md). |
| Abdelfatah | Review Section 9. Pull request 1 is merged. In its [Makefile](../asic/ihp_sg13g2/Makefile), `make librelane` still starts `config.yaml`, the setup of 23 December. It should start `config_bondpad_m3start.yaml`, the setup of the final run. |
| Karim | Review Section 6 and check the spelling of the name on the title page. |
| Amine | Review Section 5 and be ready to explain `pwm_channel.v`. |

## Where new files go

| File | Folder |
| --- | --- |
| Vivado `.rpt` reports | `fpga/reports/` |
| Simulation log | `sim/` |
| Waveform captures, board photographs | `docs/images/vivado/`, `docs/images/board/` |
| ASIC configuration and scripts | `asic/ihp_sg13g2/` |
| Report text | `docs/report/sections/`, one file for each part |

The folders moved on 31 December. Run `git pull` before any new work.

## Rebuild

```bash
bash run_sim.sh                                     # all RTL tests
mkdir -p build && yosys -s scripts/synth.ys         # generic netlist
vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only
make -C docs/report && make -C docs/report single   # both reports
make -C docs/report fpga                            # Vivado reports, explained
make -C docs/slides                                 # slides
```

Tested with Icarus Verilog 12.0, Yosys 0.52 and MiKTeX. Omar ran `sim_vivado.tcl` in Vivado and all three tests passed. `build_boolean.tcl` was only checked outside Vivado. The reports in `fpga/reports/` come from the project of Abdelouahab, Vivado 2026.1.

## Demo

1. All switches off, press BTN0: only LD4 is lit.
2. Raise SW0 to SW3: LD0 gets brighter and LD4 dimmer. All four on: LD0 full, LD4 off.
3. SW4 to SW7 change only LD1, SW8 to SW11 only LD2.
4. SW12 to SW15 change LD3 (LED version) or the servo angle (servo version).

## Known limits

- **Demo wrapper.** If a switch moves again within a 4-cycle (40 ns) window during an update, one LED keeps its old value until the next change. Reproduced in simulation. Fix, also simulated: move `sw_prev <= sw_s2;` from `S_EN` to `S_D0`. It is not applied, so that the source stays equal to the demonstrated version.
- **No shadow registers.** A write during a frame acts at once. Disable the controller before a new configuration.
- **Dead-time 0** switches both outputs on the same edge. Do not use it with a power stage.
- **Vivado results** in the report are for the servo version of the wrapper. The photographs show the LED version.
- **ASIC.** The output load of 6 fF is only an assumption, one net exceeds the fanout limit of 10, and the final run was resumed from an intermediate step.

## Likely questions

- **Why a clock enable and not a divided clock?** One clock domain: no crossings and one clock tree.
- **Why is center-aligned mode at half the frequency?** The counter goes up and down, so a frame lasts 2P ticks.
- **What happens if DUTY is larger than PERIOD?** The output stays at 1.
- **Is the dead-time counted in ticks?** No, in clock cycles, so it does not depend on the prescaler.
- **Why does LD4 not reach full complement brightness?** Each output loses the 100 ns dead-time from every frame, which is not visible at 1 kHz.
- **Why is the logic so small on the chip?** The chip needs 52 pads, and they set its size. The logic uses 3.8 % of the core.
- **What limits the frequency of the chip?** The register read, from `addr` to `rdata`, because it crosses the chip in one cycle without a register. Between registers the slow corner would allow 140 MHz.
- **Can the chip be fabricated?** Not yet. DRC, LVS and antenna checks pass, but the I/O loads are assumed, one net exceeds the fanout limit, and the flow was not rerun from the start with the committed files.
