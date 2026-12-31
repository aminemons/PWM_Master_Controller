# CAND1 Full-Chip ASIC Implementation Summary

**Top level:** `chip_top` (wrapping `pwm_master_controller`)  
**PDK:** IHP SG13G2 (`e73adb4045731ddec21634146d536380057f6a26`)  
**Flow:** LibreLane `Chip` flow (`3.1.0.dev8`)  
**Status:** Completed educational full-chip run (not foundry signoff)

## Toolchain Versions

| Tool | Version |
|---|---|
| LibreLane | `3.1.0.dev8` |
| Yosys | `0.70` |
| OpenROAD / OpenSTA | `26Q4` / `3.1.0` |
| KLayout | `0.30.13` |
| Magic | `8.3.706` |
| Netgen | `1.5.331` |

## Physical & Area Metrics

- **Die area:** 2000 × 2000 µm (4.000 mm²)
- **Core area:** 1199.52 × 1198.26 µm (1.437 mm²)
- **Standard-cell utilization:** 3.79% (pad-limited)
- **Standard cells:** 4,141 (54,468.3 µm²), including 264 sequential cells
- **Fill cells:** 111,417
- **Padframe:** 23 `sg13g2_IOPadIn`, 21 `sg13g2_IOPadOut4mA`, 8 supply pads (2× `VDD`, 2× `VSS`, 2× `IOVDD`, 2× `IOVSS`), 52 `bondpad_70x70_m3start`
- **Routing:** 4,124 routed nets, 202,444 µm total wire length, 27,089 vias
- **Estimated total power:** 1.39 mW (internal: 1.08 mW, switching: 0.22 mW, leakage: 0.086 mW — implementation estimate; switching activity undocumented)

## Post-Route Static Timing Analysis (10 ns / 100 MHz Target)

Constraints: 2.0 ns max input delay, 0 ns min input delay, 2.0 ns output delay, 0.25 ns clock uncertainty, 0.15 ns clock transition, 6 fF (`OUTPUT_CAP_LOAD = 6`) output load, `rst_n_PAD` false path.

| Corner | Setup WS (ns) | Reg-to-Reg Setup WS (ns) | Setup Vio. | Hold WS (ns) | Hold Vio. |
|---|---:|---:|---:|---:|---:|
| Fast (1.32 V, -40 °C) | +3.708 | +6.879 | 0 | +0.106 | 0 |
| Typical (1.20 V, 25 °C) | +2.603 | +5.427 | 0 | +0.284 | 0 |
| Slow (1.08 V, 125 °C) | +0.169 | +2.882 | 0 | +0.601 | 0 |

- **Worst setup path:** Input-to-output combinational read path (`input_PAD[4]`/`[3]` $\rightarrow$ `output_PAD[1]`).
- **Reg-to-reg slow-corner $f_{\max}$:** 140.5 MHz (does not apply to the I/O combinational read path).
- **DRV checks:** 0 max-slew violations, 0 max-cap violations, **1 max-fanout violation** (limit 10) in all three corners.

## Physical Verification

| Check | Result | Notes |
|---|---|---|
| Detailed-routing DRC | 0 errors | Clean |
| Magic DRC | 0 markers | Clean |
| KLayout DRC (`main`) | 0 markers | Clean |
| Magic Illegal Overlaps | 0 | Clean |
| Netgen LVS | Pass | Circuits match uniquely (library subcircuits black-boxed) |
| OpenROAD Antenna | 0 violations | After inserting 29 antenna diodes |
| KLayout Antenna | 0 violations | Clean |
| KLayout Density | 0 markers | M1 50.26%, M2 41.50%, M3 47.75%, M4 48.78%, M5 49.30%, TM1 48.16%, TM2 45.98% |
| Magic/KLayout XOR | 0 differences | Executed prior to seal-ring and filler stages |
| Disconnected pins | 0 | Clean |

## Limitations & Caveats

- **Reproducibility:** `CAND1` was resumed from `KLayout.Filler` using `config_candidate.yaml` alongside untracked `compat/` files; full from-scratch rerun from committed configs is recommended.
- **Provisional I/O constraints:** The 6 fF output load is very light relative to real package/board loads.
- **Open items:** 1 max-fanout violation (net unidentified in audit), 112 lint warnings, 10 skipped LEF58 enclosure rules without `CUTCLASS`, formal equivalence checking (`Yosys.EQY`) disabled, no gate-level/SDF post-route simulation in the `CAND1` audit, and indicative-only typical-corner IR-drop (`VSRC_LOC_FILES` not supplied).
- **Artifact timestamp check:** Final GDS views are timestamped later (23:59) than the KLayout DRC log (21:51); verify byte identity against the DRC input before stronger signoff claims.
- **Large binary artifacts:** Final GDSII (`chip_top.gds`, ~50 MB) and OpenDB files are excluded from Git; see `SHA256SUMS.txt` for artifact hashes.
