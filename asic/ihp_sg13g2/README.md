# PWM Master Controller — IHP SG13G2 Full-Chip ASIC

This directory is the full-chip ASIC implementation workspace for
`pwm_master_controller`.

**Target PDK:** IHP SG13G2  
**Flow:** LibreLane `Chip` flow (Yosys + OpenROAD + KLayout)  
**Scope:** standard-cell core, signal I/O pads, core/I/O supply pads, bondpads,
pad ring, power distribution, ESD-aware integration review, physical checks,
and final GDSII assembly.

> **Status: preparation baseline.** The wrappers and flow configuration have
> not yet been executed. Timing, output drive, power-pad quantities, bondpad
> assets, and die/core geometry remain subject to validation.

## Workspace map

- `src/chip_top.sv`: IHP pad instances and full-chip ports.
- `src/chip_core.sv`: mapping from pad buses to the PWM core.
- `src/reset_sync.sv`: asynchronous assertion/synchronous release reset.
- `librelane/config.yaml`: full-chip flow and pad placement.
- `librelane/chip_top.sdc`: initial timing constraints.
- `librelane/pdn_cfg.tcl`: core power-grid configuration.
- `padframe/pinout.csv`: proposed 44-signal pinout.
- `power_esd/`: supply-domain and ESD integration notes.
- `docs/`: implementation plan, validation matrix, and result template.

The team RTL remains in the repository's top-level `rtl/` directory and is
referenced by the flow; it is not duplicated here.

## Functional interface

The chip retains the existing 44 logical signals:

- Inputs: `clk`, `rst_n`, `we`, `addr[3:0]`, `wdata[15:0]` (23 bits).
- Outputs: `rdata[15:0]`, `pwm_out[3:0]`, `pwm0_n` (21 bits).

The parallel programming interface is intentionally preserved. Do not
reorder pad-array bits without updating the wrapper, config, CSV, and tests.

## Initial assumptions (not frozen)

| Item | Initial value | Validation needed |
|---|---|---|
| Core supply | 1.2 V nominal | Confirm PDK revision and library limits |
| I/O supply | 3.3 V nominal | Confirm pad-cell limits/sequence |
| Clock period | 10 ns (100 MHz) | Confirm ASIC requirement |
| Output pad | 4 mA variant | Confirm external load and edge rate |
| Core VDD/VSS pads | 2 each | Current, package, IR-drop and ESD review |
| IOVDD/IOVSS pads | 2 each | I/O current, package and ESD review |
| Die area | 2000 x 2000 um | Recalculate from pad geometry |
| Core area | 1200 x 1200 um | Recalculate from mapped cell area and PDN |

## Prerequisites and setup

Install Nix according to the
[LibreLane Nix installation guide](https://librelane.readthedocs.io/en/latest/installation/nix_installation/index.html).

The Nix flake and lock file are based on the official
[IHP SG13G2 LibreLane full-chip template](https://github.com/IHP-GmbH/ihp-sg13-librelane-template).
The Makefile pins the PDK revision used by that template.

The SG13G2 bondpad macro is an extra asset outside the PDK checkout. Provision
it following [ip/README.md](ip/README.md) before attempting the chip flow.

From this directory:

```bash
nix develop
make clone-pdk
make check-pdk
make versions
```

Run the current team RTL regression from the repository root:

```bash
cd ../..
bash run_sim.sh
```

Then return to this directory and attempt the initial physical flow:

```bash
cd asic/ihp_sg13g2
make librelane
```

The first run is a configuration-validation exercise. Inspect the logs and
reports; do not assume success merely because a run directory was created.

## Common commands

```bash
make help
make clone-pdk
make check-pdk
make versions
make sim
make librelane
make openroad
make klayout
make clean-runs
```

## Stage gates

1. Confirm clock, external I/O timing, reset, package, and load assumptions.
2. Rerun the existing RTL regression and archive logs.
3. Validate pad mapping and top-level elaboration.
4. Review technology-mapped synthesis and all warnings.
5. Recalculate padframe and core dimensions from measured geometry/area.
6. Validate core PDN and separate I/O supply connections.
7. Complete placement, CTS, detailed routing, and parasitic extraction.
8. Review post-route setup/hold timing and physical checks.
9. Generate and inspect final full-chip GDSII.

See [IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md) and
[VALIDATION_MATRIX.md](docs/VALIDATION_MATRIX.md).

## Qualification limits

GDSII generation does not prove manufacturability. DRC, LVS, antenna, density,
timing, power-integrity, and ESD results must be reported separately. Checks
that were skipped or unsupported must be stated explicitly. This educational
open-source project must not claim production-qualified silicon or foundry
signoff.
