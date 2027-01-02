# PWM Master Controller

Four-channel PWM controller in Verilog, from RTL to an FPGA prototype and a GDSII layout.
Mini-project of the module MNE303, EDA for Digital Circuits, ENSNN.

[Report (PDF)](docs/report/PWM_Report_single_column.pdf) · [Slides (PDF)](docs/slides/PWM_Slides.pdf) · [Final layout (GDS)](https://github.com/aminemons/PWM_Master_Controller/releases/tag/v1.0-cand1) · [What is left to do](docs/HANDOVER.md)

![Block diagram of the controller](docs/images/architecture.png)

- Four independent channels, 16-bit period and duty cycle
- Edge-aligned and center-aligned modes
- Complementary output with programmable dead-time on channel 0
- 16-bit register interface, one clock domain

## Key results

| Stage | Result |
| --- | --- |
| Simulation | 595,418 datapath checks, 811 control checks and 132 integration checks pass |
| Synthesis (Yosys) | 262 flip-flops, no latch; the netlist passes the same 132 checks with generic gates and with IHP cells |
| FPGA | Runs on a RealDigital Boolean board (Spartan-7); the LEDs match the simulation. 486 LUTs, 297 flip-flops, 100 MHz with +1.54 ns slack (Vivado 2026.1) |
| ASIC | IHP SG13G2, 130 nm, 2 × 2 mm chip; 100 MHz with +0.17 ns slack in the slow corner; DRC, LVS and antenna clean |

The ASIC run is an educational result, not a foundry signoff. Its limits are listed in the [run summary](asic/results/CAND1/SUMMARY.md).

| Board | Chip |
| --- | --- |
| ![Boolean board with the LEDs lit](docs/images/board/board_660F.jpg) | ![Final chip layout](docs/images/layout/chip_top.png) |

## Folders

| Folder | Content |
| --- | --- |
| [`rtl/`](rtl) | Verilog sources |
| [`tb/`](tb) | Self-checking testbenches |
| [`constraints/`](constraints) | `.xdc` files for the Boolean and Arty A7 boards |
| [`scripts/`](scripts) | Vivado build and simulation scripts, Yosys script |
| [`sim/`](sim/README.md) | Simulation results and Vivado waveform layouts |
| [`fpga/`](fpga) | Board wrappers, [board signals](fpga/BOARD_TIMING.md), [Vivado reports](fpga/reports/README.md) |
| [`asic/`](asic/README.md) | ASIC flow, final results and report excerpts |
| [`docs/`](docs) | [Report](docs/report), [slides](docs/slides), [images](docs/images), RTL guide, schematic |

## Team

| Member | Part | Main files |
| --- | --- | --- |
| B. Abdelouahab | Architecture, integration | `rtl/pwm_master_controller.v`, `tb/tb_pwm_master_controller.sv` |
| A. Allab | PWM datapath, Git | `rtl/amine/`, `tb/tb_amine_datapath.sv` |
| Karim | Control logic | `rtl/karim/`, `tb/tb_karim_control.sv` |
| Rouina Omar El Farouk | Verification, FPGA | `fpga/`, `tb/tb_boolean_led_top.sv` |
| K. Abdelfatah | ASIC layout | `asic/` |

## Run it

All commands start from the repository root.

```bash
bash run_sim.sh                                    # every RTL test, about one minute
mkdir -p build && yosys -s scripts/synth.ys        # generic synthesis
bash scripts/gate_test_ihp.sh                      # test on IHP cells, in IIC-OSIC-TOOLS
bash scripts/chip_top_test.sh                      # test through the chip pads, in IIC-OSIC-TOOLS
vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only
make -C docs/report && make -C docs/report single  # report
make -C docs/slides                                # slides
```

- **Boolean board.** Four switches set the duty cycle of one channel (n/15, 1.04 kHz). LD0 to LD3 show the channels and LD4 the complementary output of channel 0. BTN0 is the reset. Without `-tclargs led_only`, channel 3 drives a servo motor at 50 Hz on pin M14.
- **Arty A7-100.** `vivado -mode batch -source scripts/build_arty.tcl` builds a fixed 1 kHz demo with 25, 50, 75 and 90 % and a dead-time of 200 ns.
- **Vivado simulation.** See [`sim/README.md`](sim/README.md).

The register map and the programming order are in Sections 3 and 6 of the report. Write `CTRL = 0` first and `CTRL` last: the registers act at once, without shadow registers.
