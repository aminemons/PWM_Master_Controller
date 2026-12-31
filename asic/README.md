# ASIC Flow

The ASIC implementation targets the **IHP SG13G2** PDK using the **LibreLane `Chip` flow (`3.1.0.dev8`)**, with `chip_top` wrapping `pwm_master_controller` and exposing the configuration bus and PWM outputs through a full padframe. (The FPGA wrapper is specific to the demonstration board.)

**Current Status:** Completed educational full-chip run (`CAND1` — not foundry signoff). See [`SUMMARY.md`](results/CAND1/SUMMARY.md) for full metrics, toolchain versions, and open caveats.

| Step | Status | Deliverable |
| --- | --- | --- |
| RTL and functional verification | Completed | RTL (`rtl/*.v`), three testbenches, archived results |
| Generic synthesis | Completed | Run `mkdir -p build && yosys -s scripts/synth.ys` from the repository root |
| Select PDK, standard-cell library and clock target | Completed | IHP SG13G2 (`e73adb4045731ddec21634146d536380057f6a26`), 100 MHz (10 ns) clock target |
| Technology mapping and floorplan | Completed | 4,141 standard cells; 2000 × 2000 µm die, 1199.52 × 1198.26 µm core (3.79% util., pad-limited), 52 bondpads |
| Placement, clock tree and routing | Completed | 4,124 routed nets; 0 setup/hold violations across Fast, Typical, and Slow corners |
| Physical verification and export | Completed | 0 DRC errors (OpenROAD, Magic, KLayout), Netgen LVS pass, 0 antenna/density violations, GDSII exported |

## Key Artifacts & Notes

* **Implementation Report:** [`SUMMARY.md`](results/CAND1/SUMMARY.md) contains full area, power, multi-corner STA, and physical verification tables, along with known limitations (such as 1 max-fanout violation, provisional 6 fF output load, and reproducibility notes).
* **GDSII Checksums:** Large binary outputs (`*.gds`, `*.odb`, `*.def`, `*.spef`, `librelane/runs/`) are excluded from Git via `.gitignore`. Verify downloaded GDSII binaries against [`SHA256SUMS.txt`](results/CAND1/SHA256SUMS.txt) (or download `chip_top.gds` from the [v1.0-cand1 release](https://github.com/aminemons/PWM_Master_Controller/releases/tag/v1.0-cand1)).
* **Full ASIC report:** [`CAND1_ASIC_Report.pdf`](ihp_sg13g2/docs/CAND1_ASIC_Report.pdf), by K. Abdelfatah.
* **Report excerpts and metrics:** [`REPORTS.md`](results/CAND1/REPORTS.md).
* **Flow sources:** the configuration, constraints, chip top and bondpad are in [pull request 1](https://github.com/aminemons/PWM_Master_Controller/pull/1) until it is merged.
