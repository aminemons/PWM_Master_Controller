# Part I — System specification, architecture and project management

## Objective

Design and verify a programmable, four-channel PWM controller for MNE303 (theme P5). Demonstrate the design on FPGA and use its RTL as the starting point for ASIC implementation. This part describes the specification, the architecture, and how the five team members organized the work.

Requirements of the handout: four independent channels with programmable period and duty cycle (at least 8-bit resolution), edge-aligned and center-aligned modes, one complementary pair with programmable dead-time, an FPGA demonstration dimming LEDs, a small register interface, and a single system clock.

## Specification

| Item | Decision |
|---|---|
| Clocking | One clock `clk`, active-low asynchronous reset `rst_n`. Slower timing comes from a clock enable (tick every `PRESCALE + 1` cycles), not from a generated clock. No memory macros. |
| Channels | Four channels, 16-bit `PERIOD` and `DUTY` registers (minimum required: 8 bits). |
| Modes | Edge-aligned and center-aligned, selected per channel. |
| Complementary pair | Channel 0, with an 8-bit dead-time counted in system clock cycles. |
| Register interface | `we`, `addr[3:0]`, `wdata[15:0]`, combinational read-back `rdata[15:0]`. |
| Registers | `CTRL`, `PRESCALE`, `DEAD_TIME`, `STATUS` (read-only), `PERIOD0–3`, `DUTY0–3`. Addresses `0xC–0xF` reserved. Controller disabled after reset. |

With prescaler value $S$, period $P$ and duty $D$:

$$f_{edge} = \frac{f_{clk}}{(S+1)\,P}, \qquad duty = \frac{D}{P}, \qquad f_{center} = \tfrac{1}{2} f_{edge}$$

Example: at 100 MHz with $S=9$, $P=1000$, $D=250$ the edge-aligned output is 10 kHz at 25 %.

**Programming order.** (1) write `CTRL = 0` and wait two clock edges; (2) program divider, periods, widths and dead-time; (3) write `CTRL` last to enable the controller.

## Architecture

The register interface stores global and channel settings. A shared prescaler produces a clock enable for the four channel counters. Each channel compares its counter with a programmable duty threshold and supports edge or center alignment. Channel 0 also provides a complementary output with programmable dead-time. The ASIC top exposes the register interface directly. The FPGA demo writes a fixed configuration after reset for oscilloscope measurements.

The design was split into three parts developed in parallel: the datapath (`pwm_prescaler`, `pwm_channel`), the control logic (`pwm_regif`, `pwm_deadtime`) and the top-level integration (`pwm_master_controller`). The ports between them were frozen early so each designer could work and test independently.

![Fig. 1 — Detailed architecture of the four-channel PWM controller](fig1_architecture.png)

*Fig. 1 — Architecture. The register interface feeds the prescaler, the four channels and the dead-time unit; channel 0 drives the complementary pair; the five output levels `{pwm0_n, pwm_out[3:0]}` are read back in `STATUS`. Owners are shown under each block.*

## Team and governance

Technical roles follow the handout. Each member also holds one management role and is the referent of the group on that topic.

| Member | Technical role | Management role |
|---|---|---|
| B. Abdelouahab | Team leader, architect | Project Manager, Documentation (shared) |
| A. Allab | RTL designer (datapath) | Git Manager (repository) |
| Karim | RTL designer (control) | Designer Manager, Documentation (shared) |
| R. Omar | Verification and FPGA | Test Manager |
| K. Abdelfatah | Physical design | — |

The Project Manager owns the specification, the register map and the roadmap, and arbitrates every interface change. The repository is the responsibility of Amine Allab (RTL designer). The Designer Manager checks that each block respects the agreed ports. The Test Manager does not close a block without a self-checking testbench. Documentation, including the final report, is shared by the Project Manager and the Designer Manager. Regular checkpoints compare progress with the plan.

## Roadmap, tools and quality

Work was organized in four successive phases. The RTL is frozen at the end of Phase 2 so FPGA and ASIC work start from a stable design.

| Phase | Expected output |
|---|---|
| 1. Specification | Block diagram, register map, port lists, first RTL |
| 2. RTL and tests | Complete RTL, passing testbenches, first synthesis |
| 3. FPGA and ASIC | Board demo, first full ASIC run |
| 4. Closure | Timing, DRC/LVS, report, slides, repository |
| Defence | 15 min talk and live demo, 10 min questions |

![Fig. 2 — Complete project flow](fig2_project_flow.png)

*Fig. 2 — Project flow from specification to defence, with owner, tools and output of each stage. Dashed arrow: failed checks send the design back to the RTL stage.*

Every grading point has an owner: RTL and verification (Allab, Karim, Omar), FPGA demo (Omar), ASIC flow (Abdelfatah), report (all).

RTL is Verilog-2001, testbenches are SystemVerilog, simulated with Icarus Verilog 11.0 and checked with Yosys 0.71. The FPGA files are in `fpga/`, the ASIC synthesis script is `synth.ys`, and everything is kept in this repository (`rtl/`, `tb/`, `doc/`, `fpga/`, `report/`, `validation/`, `run_sim.sh`).

## Verification

The repository contains datapath, register/dead-time, and integrated RTL testbenches. One command, `bash run_sim.sh`, runs the three self-checking testbenches and stops at the first failure.

| Testbench | Scope | Checks |
|---|---|---|
| `tb_amine_datapath.sv` | prescaler and channels | 595,418 |
| `tb_karim_control.sv` | register interface and dead-time | 811 |
| integration testbench | complete controller (also re-run on the synthesized netlist) | 132 |

Simulation settings and observed results are reported with the verification part; the measured FPGA periods, duty cycles and complementary-output timing are documented once the hardware tests are complete.

## Problems and risks

- **Interface drift.** Register map and ports frozen early; each block tested against them.
- **Reconfiguration during a frame.** Registers feed the blocks directly, so a write inside a frame can change its width. The programming order above disables the controller first.
- **Dead-time.** A pulse shorter than the dead-time can vanish, and a zero dead-time switches both outputs on the same edge. Tested for 0, 1, 2 and 255 cycles.
- **Dependencies.** The ASIC flow depends on a frozen RTL, so physical design runs in parallel with verification.

## Contribution of each member

- **B. Abdelouahab** (Project Manager): specification, block diagram, register map, top level `pwm_master_controller.v`, roadmap; documentation and report (shared).
- **A. Allab** (datapath, Git Manager): `pwm_prescaler.v`, `pwm_channel.v`, `tb_amine_datapath.sv`; owner of the Git repository.
- **Karim** (control, Designer Manager): `pwm_regif.v`, `pwm_deadtime.v`, `tb_karim_control.sv`; documentation and report (shared).
- **R. Omar** (verification and FPGA, Test Manager): integration testbench, FPGA project, constraints, demo.
- **K. Abdelfatah** (physical design): synthesis, floorplan, placement, routing, timing, DRC/LVS.

## IEEE formatting

The IEEE-style typeset version of this part (two columns, same layout as the course reference paper) is in this same folder: open `PWM_Project_Management.pdf`, or compile `main.tex` (with `preamble.tex`, `fig1.tex`, `fig2.tex`; see `README.md` and `Makefile`).

## References

1. M. Bakiri, "MNE303 — TP Mini-Project: Digital IC Design (RTL to GDS)," course handout, ENSNN.
2. Four-Channel PWM Controller repository, https://github.com/aminemons/PWM_Master_Controller
