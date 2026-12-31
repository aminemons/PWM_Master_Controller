# ASIC Implementation

The project uses `pwm_master_controller` as the digital ASIC core.

## Selected target

The team selected **IHP SG13G2** for a **full-chip educational implementation**:
standard-cell core, 44 functional signal pads, 8 core/I/O supply pads,
52 custom `bondpad_70x70_m3start` bondpads, pad-ring assembly, core PDN,
physical verification, and GDSII export.

- Workspace: [asic/ihp_sg13g2](ihp_sg13g2/README.md)
- Latest audited run summary: [CAND1 Results](ihp_sg13g2/results/CAND1/SUMMARY.md)
- Final GDSII checksums: [SHA256SUMS.txt](ihp_sg13g2/results/CAND1/SHA256SUMS.txt)

## Current status (Run `CAND1`)

| Stage | Status | Deliverable / Result |
|---|---|---|
| RTL and functional verification | Complete | RTL, three self-checking testbenches, gate-level re-run |
| SG13G2 workspace | Complete | Nix environment, pinned PDK (`e73adb40...`), LibreLane `3.1.0.dev8` |
| Full-chip wrapper & pad mapping | Complete | `chip_top.sv`, `chip_core.sv`, `reset_sync.sv`, 44 signal + 8 supply pads |
| Synthesis & technology mapping | Complete | Yosys 0.70, 4,141 standard cells (264 sequential), 0 unmapped cells |
| Floorplan, pad ring & core PDN | Complete | 2000 × 2000 µm die, 1199.52 × 1198.26 µm core (3.79% util.), 0 PDN errors |
| Placement, CTS & routing | Complete | 4,124 routed nets, 202,444 µm wirelength, 27,089 vias, 0 DRT DRC errors |
| Post-route STA (100 MHz target) | Met (provisional SDC) | Slow setup +0.169 ns, fast hold +0.106 ns, 0 setup/hold/slew/cap vio., 1 max-fanout vio. |
| Physical verification | Clean (educational scope) | 0 Magic DRC, 0 KLayout DRC (`main`), clean Netgen LVS, 0 antenna/density errors |
| Full-chip GDSII export | Complete (excluded from Git) | Final GDSII checksums recorded in `results/CAND1/SHA256SUMS.txt` |

> **Qualification note:** `CAND1` is a completed educational full-chip
> implementation, not a fabrication-ready foundry signoff. Timing closure
> assumes provisional I/O constraints (6 fF output load), one max-fanout
> violation remains, and `CAND1` was resumed from `KLayout.Filler`. See the
> [CAND1 summary](ihp_sg13g2/results/CAND1/SUMMARY.md) for full caveats.
