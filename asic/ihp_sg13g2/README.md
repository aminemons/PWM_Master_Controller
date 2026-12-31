# PWM Master Controller — IHP SG13G2 Full-Chip ASIC

This directory is the full-chip ASIC implementation workspace for
`pwm_master_controller`.

- **Target PDK:** IHP SG13G2 (revision `e73adb4045731ddec21634146d536380057f6a26`)
- **Flow:** LibreLane `Chip` flow (`3.1.0.dev8`) — Yosys `0.70`, OpenROAD `26Q4`, OpenSTA `3.1.0`, KLayout `0.30.13`, Magic `8.3.706`, Netgen `1.5.331`
- **Scope:** Standard-cell core, 44 signal I/O pads, 8 core/I/O supply pads, 52 `bondpad_70x70_m3start` bondpads, pad ring, core PDN, multi-corner STA, physical verification, and final GDSII assembly.

> **Status: Completed educational full-chip run (`CAND1`).** Post-route STA
> passes across fast/typical/slow corners under provisional I/O constraints
> (100 MHz, 6 fF output load) with zero reported Magic DRC, KLayout DRC
> (`main`), antenna, density, and Netgen LVS errors. This run is **not**
> foundry signoff; see [results/CAND1/SUMMARY.md](../results/CAND1/SUMMARY.md)
> for all limitations and open items.

## Workspace map

The files below are in [pull request 1](https://github.com/aminemons/PWM_Master_Controller/pull/1) until it is merged. The results are in [`asic/results/CAND1/`](../results/CAND1/SUMMARY.md).

- `src/chip_top.sv`: IHP pad instances and full-chip ports.
- `src/chip_core.sv`: Mapping from pad buses to `pwm_master_controller`.
- `src/reset_sync.sv`: Asynchronous-assertion, synchronous-release reset synchronizer.
- `librelane/config.yaml` / `config_bondpad_m3start.yaml`: Full-chip flow, pad placement, and post-GRT timing-closure configuration.
- `librelane/chip_top.sdc`: Provisional 10 ns (100 MHz) timing constraints.
- `librelane/pdn_cfg.tcl`: Core power-grid configuration.
- `padframe/pinout.csv`: 44-signal padframe pinout.
- `power_esd/`: Supply-domain and ESD integration notes.
- `ip/`: Custom `bondpad_70x70_m3start` bondpad macro assets.
- `compat/`: Flow compatibility files used in `CAND1`.
- `results/CAND1/`: Audited run summary (`SUMMARY.md`) and final GDSII hashes (`SHA256SUMS.txt`).
- `docs/`: Implementation plan and supporting documentation.

The team RTL remains in the repository's top-level `rtl/` directory and is
referenced directly by the flow; it is not duplicated here.

## Functional interface

The chip preserves the 44 logical signals of `pwm_master_controller`:

- **Inputs (23):** `clk`, `rst_n`, `we`, `addr[3:0]`, `wdata[15:0]` (`sg13g2_IOPadIn`).
- **Outputs (21):** `rdata[15:0]` (`output_PAD[15:0]`), `pwm_out[3:0]` (`output_PAD[19:16]`), `pwm0_n` (`output_PAD[20]`) (`sg13g2_IOPadOut4mA`).
- **Supplies (8):** 2× `VDD`, 2× `VSS`, 2× `IOVDD`, 2× `IOVSS`.

Do not reorder pad-array bits without updating the wrapper, LibreLane config, pinout CSV, and testbenches.

## Key `CAND1` parameters and status

| Item | `CAND1` Value | Qualification / Notes |
|---|---|---|
| Core supply | 1.2 V nominal (1.08–1.32 V corners) | Evaluated across fast/typ/slow PVT |
| I/O supply | 3.3 V nominal | Separate I/O and core rails configured |
| Clock target | 10 ns (100 MHz) | Slow setup WS +0.169 ns; reg-to-reg +2.882 ns (140.5 MHz) |
| Output pad & load | `sg13g2_IOPadOut4mA`, 6 fF load | Provisional light load; re-verify against board/package load |
| Die / core area | 2000 × 2000 µm / 1199.52 × 1198.26 µm | 3.79% stdcell utilization (pad-limited, 4,141 stdcells) |
| DRC / LVS / Antenna | 0 DRC, clean LVS, 0 antenna | Library subcircuits black-boxed in LVS; 1 max-fanout vio. open |

## Prerequisites and setup

Install Nix according to the
[LibreLane Nix installation guide](https://librelane.readthedocs.io/en/latest/installation/nix_installation/index.html).
The Nix flake and lock file are based on the official
[IHP SG13G2 LibreLane full-chip template](https://github.com/IHP-GmbH/ihp-sg13-librelane-template).

From this directory:

```bash
nix develop
make clone-pdk
make check-pdk
make versions
