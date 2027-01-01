# IHP SG13G2 Metal3-Start Bondpad Experiment

- **Project:** PWM Master Controller ASIC
- **PDK:** IHP SG13G2
- **PDK revision:** `e73adb4045731ddec21634146d536380057f6a26`
- **Experiment date:** 23 December 2026
**Status:** Experimental improvement validated by full-chip implementation and minimum IHP DRC; not yet foundry signoff.

## 1. Executive summary

The project originally used a custom 70 µm × 70 µm bondpad whose GDS included Metal2 and Via2 geometry. The official IHP full DRC reported 244 `Pad.fR_M2` findings.

An alternative bondpad was generated from the IHP SG13G2 KLayout PCell with `bottomMetal=3` and `topMetal=TM2`. The resulting GDS contains no Metal2 or Via2 shapes. A matching LEF was prepared and integrated through a separate LibreLane configuration.

The experimental full-chip GDS was checked with the official IHP full rule set. The `Pad.fR_M2` count decreased from 244 to zero. The experimental GDS also passed the official IHP minimum DRC. LibreLane routing DRC, KLayout DRC, antenna verification and Netgen LVS passed.

The full recommended-rule DRC still reports 312 pad-related findings in other categories. Magic DRC, Magic illegal-overlap checks and slow-corner setup timing also remain unresolved. Therefore, this is a measured improvement over the original implementation, not a claim of complete signoff or manufacturing readiness.

## 2. Original implementation and baseline

Original bondpad assets:

```text
asic/ihp_sg13g2/ip/sg13g2_bondpad_70x70_novias/
├── gds/bondpad_70x70_novias.gds
├── lef/bondpad_70x70_novias.lef
└── vh/bondpad_70x70_novias.v
```

Original LibreLane configuration: `asic/ihp_sg13g2/librelane/config.yaml`.

The original configuration selected:

```yaml
PAD_BONDPAD_NAME: bondpad_70x70_novias
EXTRA_GDS:
  - dir::../ip/sg13g2_bondpad_70x70_novias/gds/bondpad_70x70_novias.gds
EXTRA_LEFS:
  - dir::../ip/sg13g2_bondpad_70x70_novias/lef/bondpad_70x70_novias.lef
IGNORE_DISCONNECTED_MODULES:
  - bondpad_70x70_novias
```

Original full-chip LibreLane run:

```text
asic/ihp_sg13g2/librelane/runs/RUN_2026-12-22_09-33-12/
```

The original full IHP DRC report is:

```text
ihp-full-drc/chip_top_chip_top_full.lyrdb
```

The original minimum IHP DRC passed. The original full recommended-rule run reported the seven pad-rule categories listed in Section 6.

## 3. Experimental bondpad construction

The experimental bondpad was generated using the IHP SG13G2 KLayout PCell with:

- Diameter: 70.0 µm
- Shape: square
- Bottom metal: Metal3
- Top metal: TopMetal2 (`TM2`)

The generated PCell geometry was aligned to a wrapper origin so that the GDS top-cell bounding box is exactly 0–70 µm in both X and Y.

Experimental assets:

```text
asic/ihp_sg13g2/ip/sg13g2_bondpad_70x70_m3start/
├── gds/bondpad_70x70_m3start.gds
├── lef/bondpad_70x70_m3start.lef
└── vh/                         # no Verilog stub was added
```

The generated GDS was inspected and reported:

```text
Top cell: bondpad_70x70_m3start
Bounding box: X=0.000..70.000 µm, Y=0.000..70.000 µm
Dimensions: 70.000 × 70.000 µm
Database unit: 0.001 µm
```

The GDS layer inspection confirmed that Metal2 (`10/0`) and Via2 (`29/0`) are absent. Metal3, Metal4, Metal5, TopMetal1 and TopMetal2 are present.

The LEF macro is named `bondpad_70x70_m3start`, has size 70.0 × 70.0 µm and defines one `pad` pin. Its pin is exposed on Metal2 through TopMetal2, while its obstruction geometry starts at Metal3 and continues through TopMetal2. OpenROAD successfully parsed the technology LEF, I/O LEF and experimental LEF. An OpenDB check confirmed the macro name, dimensions, pin and five obstruction layers.

The original experimental GDS and LEF were copied into the project IP directory without modification. At copy time, SHA-256 hashes matched the source files:

```text
GDS  360568cc693efc934eea06f353ff4357324325fbebb250364f1baac097597099
LEF  20ce875909a4503aba6efcc59566599acc933da4d78c95510cf02a7da02cda49
```

## 4. Experimental configuration and integration

A separate configuration was created:

```text
asic/ihp_sg13g2/librelane/config_bondpad_m3start.yaml
```

Only the bondpad selection and associated asset paths / ignored disconnected module name were changed. The original `config.yaml` was left unchanged.

Experimental settings:

```yaml
PAD_BONDPAD_NAME: bondpad_70x70_m3start
EXTRA_GDS:
  - dir::../ip/sg13g2_bondpad_70x70_m3start/gds/bondpad_70x70_m3start.gds
EXTRA_LEFS:
  - dir::../ip/sg13g2_bondpad_70x70_m3start/lef/bondpad_70x70_m3start.lef
IGNORE_DISCONNECTED_MODULES:
  - bondpad_70x70_m3start
```

The official PDK pad-bondpad offset was not changed. The PadRing log reported `(5.0, -70.0)` for the new bondpad placements.

The separate PadRing test completed through `OpenROAD.PadRing` and wrote its ODB and DEF. The log reported 23 input pads, 21 output pads and 8 power pads (52 pad cells total). The generated DEF referenced the experimental macro and had no references to the original macro.

PadRing test run:

```text
asic/ihp_sg13g2/librelane/runs/EXP_BONDPAD_M3START_PADRING_20261223/
```

## 5. Full experimental implementation

Full experimental LibreLane run:

```text
asic/ihp_sg13g2/librelane/runs/EXP_BONDPAD_M3START_FULL_20261223/
```

The Chip flow reached stage 83/83 and generated final views. The final experimental GDS used for official IHP DRC was:

```text
asic/ihp_sg13g2/librelane/runs/EXP_BONDPAD_M3START_FULL_20261223/final/gds/chip_top.gds
```

SHA-256:

```text
61c07bd696130a13f20e0dd564db230cabb318fdf0b172fb8af0722a150acbc4
```

### LibreLane and connectivity results

| Check | Experimental result |
|---|---:|
| Chip flow | 83/83 stages completed |
| Detailed-routing DRC | 0 final errors |
| LibreLane KLayout DRC | 0 errors |
| Antenna verification | Passed; 0 violating nets/pins in metrics |
| Netgen LVS | Passed; circuits match uniquely |
| LVS device/net/property differences | 0 |
| Hold violations | 0 |
| Maximum slew violations | 0 |
| Maximum capacitance violations | 0 |
| Maximum fanout violations | 1 |
| Power-grid violations | 0 |

### Timing results

The experimental results were identical to the original metrics for the compared timing quantities.

| Metric | Slow corner (`nom_slow_1p08V_125C`) |
|---|---:|
| Setup WNS | -0.349642 ns |
| Setup TNS | -1.205423 ns |
| Setup violation count | 8 |
| Register-to-register setup WNS | +2.927352 ns |
| Register-to-register setup violations | 0 |
| Hold WNS | 0 ns |

The slow-corner setup violations remain an open timing issue. The bondpad experiment did not improve or worsen the reported timing metrics. No SDC changes were made as part of this experiment.

### Other outstanding LibreLane checks

| Check | Original | Experimental |
|---|---:|---:|
| Magic DRC error count | 2,441 | 2,441 |
| Magic illegal-overlap error count | 15,378 | 15,378 |

The counts are unchanged. Their underlying causes have not been resolved or independently reclassified by this experiment; they should remain separate investigation items.

## 6. Official IHP DRC comparison

Both full DRC runs used the same pinned IHP SG13G2 PDK revision and the official `run_drc.py` runner in deep mode. The full run did not pass `--minimum_drc` or `--no_recommended`, so recommended rules were included.

### Rule-by-rule comparison

The following values are the counts of RDB violation items grouped by their `<category>` field, as extracted from the original and experimental merged `.lyrdb` reports.

| Rule | Original | Experimental | Change |
|---|---:|---:|---:|
| `Pad.d1R` | 34 | 34 | 0 |
| `Pad.fR_M2` | 244 | **0** | **-244** |
| `Pad.fR_M3` | 52 | 52 | 0 |
| `Pad.fR_M4` | 52 | 52 | 0 |
| `Pad.fR_M5` | 52 | 52 | 0 |
| `Pad.fR_TM1` | 52 | 52 | 0 |
| `Pad.fR_TM2` | 70 | 70 | 0 |
| **Total RDB items** | **556** | **312** | **-244** |

This is a 43.9% reduction in the counted IHP full-DRC report items. The target `Pad.fR_M2` category decreased from 244 to zero. No new rule category appeared in the experimental report.

The full DRC still exits with status 1 because the remaining pad-related categories are present. This result should not be described as a full-rule DRC pass.

### Minimum IHP DRC

The experimental final GDS was separately checked with the official runner using `--minimum_drc`, deep mode, and four workers. The run completed in 296.39 seconds and reported:

```text
KLayout DRC Check Passed:
No DRC violations detected in the layout.
```

The temporary PDK `versions.txt` file required by the DRC runner was removed after the successful run.

## 7. Conclusion

The Metal3-start bondpad is a validated improvement for the specific `Pad.fR_M2` problem:

- It is a 70 µm × 70 µm PCell-derived GDS macro with matching LEF.
- It integrates into the full chip PadRing while retaining the official PDK offset.
- It completes the full LibreLane Chip flow.
- It passes the official IHP minimum DRC.
- It passes Netgen LVS and antenna verification.
- It eliminates all 244 original `Pad.fR_M2` report items.

However, the experiment is **not a complete foundry signoff**. The full recommended-rule report still contains 312 items in `Pad.d1R`, `Pad.fR_M3`, `Pad.fR_M4`, `Pad.fR_M5`, `Pad.fR_TM1` and `Pad.fR_TM2`. Magic DRC, Magic illegal-overlap checks and slow-corner setup timing also remain outstanding.

Do not claim that the design is manufacturing-ready based solely on these results. The acceptability of the remaining recommended pad rules should be confirmed with IHP / the relevant PDK maintainers or the intended fabrication flow.

## 8. Recommended project-management actions

1. Preserve the original bondpad assets and original `config.yaml` as the baseline.
2. Keep `config_bondpad_m3start.yaml` and the experimental IP directory separate until the remaining rule findings have been reviewed.
3. Keep the run directories and DRC reports as experiment evidence; do not clean or delete them.
4. Add this report to the repository under `asic/ihp_sg13g2/docs/`.
5. Before promoting the experimental bondpad to the default configuration, review the remaining recommended rules with IHP and decide how the Magic DRC / illegal-overlap and setup timing issues will be handled.
6. If the experimental configuration is later promoted, update the project's Makefile and IP README checks/documentation so that they describe the selected asset consistently. Do this as a separate reviewed change, not by silently replacing the baseline during this experiment.

## 9. Reproduction references

PDK DRC runner:

```text
$VERSION_ROOT/ihp-sg13g2/libs.tech/klayout/tech/drc/run_drc.py
```

Full experimental DRC invocation (recommended rules enabled by default):

```bash
python3 "$DRC_SCRIPT" \
  --path="$EXPERIMENT_GDS" \
  --run_dir="$OUT_DIR" \
  --topcell=chip_top \
  --run_mode=deep \
  --mp=4
```

Minimum DRC invocation:

```bash
python3 "$DRC_SCRIPT" \
  --path="$EXPERIMENT_GDS" \
  --run_dir="$OUT_DIR" \
  --topcell=chip_top \
  --run_mode=deep \
  --mp=4 \
  --minimum_drc
```

The runner required a temporary `versions.txt` at the pinned PDK version root. The file should only be created after checking that it does not already exist, and must be removed after the run. Do not commit that temporary file.

---

**Prepared from the experiment logs, reports and command outputs recorded on 23 December 2026.**
