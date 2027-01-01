# SG13G2 70x70 um Bondpad — Metal3 Start

## 1. Purpose

This directory contains an experimental 70 x 70 um square bondpad
for the IHP SG13G2 technology.

It is intended to replace the project's original custom
`bondpad_70x70_novias` macro in the separate experimental LibreLane
configuration:

`asic/ihp_sg13g2/librelane/config_bondpad_m3start.yaml`

The original configuration and original bondpad have not been modified.

This macro is an experimental integration option. It is not an
IHP-certified replacement or a foundry signoff statement.

## 2. Physical implementation

The GDS is generated from the SG13G2 KLayout technology PCell
`bondpad`.

| Property | Value |
|---|---|
| Technology | IHP SG13G2 |
| Shape | Square |
| Width | 70 um |
| Height | 70 um |
| Bottom metal | Metal3 |
| Top metal | TopMetal2 |
| GDS database unit | 0.001 um |
| GDS top cell | `bondpad_70x70_m3start` |

The generated GDS contains no Metal2 or Via2 geometry. Its bondpad
metal stack starts at Metal3 and extends through TopMetal2.

The LEF macro has:

- `CLASS COVER`
- `SITE sg13g2_ioSite`
- `SYMMETRY X Y R90`
- One signal pin named `pad`, with `DIRECTION INOUT`
- Pin geometry declared on Metal2 through TopMetal2
- Obstructions declared on Metal3 through TopMetal2
- A 70 x 70 um macro size and an origin of (0, 0)

The LEF pin-layer declaration is an abstract interface for placement
and routing. It does not mean that the GDS contains Metal2 geometry.

## 3. Files

```text
sg13g2_bondpad_70x70_m3start/
├── README.md
├── gds/
│   └── bondpad_70x70_m3start.gds
├── lef/
│   └── bondpad_70x70_m3start.lef
└── script/
    └── bondpad.py
```
## 4. Reproducible generation

The generator uses the installed IHP SG13G2 KLayout technology.

Validated environment:
- IHP SG13G2 PDK revision:
  `e73adb4045731ddec21634146d536380057f6a26`
- KLayout 0.30.13

Enter the Nix development environment and configure KLayout:

```bash
cd ~/Projects/PWM_Master_Controller-ASIC-authenticated/asic/ihp_sg13g2
nix develop

VERSION_ROOT="$HOME/.ciel/ciel/ihp-sg13g2/versions/e73adb4045731ddec21634146d536380057f6a26"
KL_DIR="$VERSION_ROOT/ihp-sg13g2/libs.tech/klayout"

export KLAYOUT_HOME="$HOME/.klayout"
export KLAYOUT_PATH="$KLAYOUT_HOME:$KL_DIR"
IP_DIR="$PWD/ip/sg13g2_bondpad_70x70_m3start"
CHECK_DIR="$(mktemp -d)"

klayout -n sg13g2 -zz \
    -r "$IP_DIR/script/bondpad.py" \
    -rd diameter=70.0 \
    -rd shape=square \
    -rd bottom_metal=3 \
    -rd gds_output="$CHECK_DIR/bondpad_70x70_m3start.gds" \
    -rd lef_output="$CHECK_DIR/bondpad_70x70_m3start.lef"

echo "Generated files are in: $CHECK_DIR"

```

Compare generated files with the committed versions before replacing
either artifact.

The validated reproduction confirmed:
- LEF definitions are equivalent when whitespace is ignored.
- All 11 GDS layers have zero geometry XOR differences.
- Total GDS geometry XOR differences: zero.

## 5. Validation summary

| Check | Result |
|---|---|
| LibreLane flow | Completed, 83/83 stages |
| Netgen LVS | Passed |
| Antenna check | Passed |
| Detailed routing DRC | 0 errors |
| LibreLane KLayout DRC | 0 errors (recommended rules disabled) |
| Official IHP minimum DRC | Passed |
| Official IHP full rule-set DRC | 312 markers remain |

### Official IHP full rule-set DRC

| Rule | Original | Metal3-start |
|---|---:|---:|
| Pad.d1R | 34 | 34 |
| Pad.fR_M2 | 244 | 0 |
| Pad.fR_M3 | 52 | 52 |
| Pad.fR_M4 | 52 | 52 |
| Pad.fR_M5 | 52 | 52 |
| Pad.fR_TM1 | 52 | 52 |
| Pad.fR_TM2 | 70 | 70 |
| **Total** | **556** | **312** |

All 244 `Pad.fR_M2` markers were eliminated, reducing the total
marker count by approximately 43.9%.

The full rule-set DRC still reports violations. The remaining markers
have not been waived or declared acceptable.

### Other whole-chip observations

The following results were unchanged from the original implementation:

- Magic DRC: 2,441 reported errors.
- Magic illegal-overlap report: 15,378 reported overlaps.
- Slow-corner setup WNS: -0.349642 ns.
- Slow-corner setup TNS: -1.205423 ns.
- Slow-corner setup violations: 8.
- Register-to-register setup WNS: +2.927352 ns, with no violations.
- Hold, maximum slew, maximum capacitance, and power-grid violations: zero.

These Magic and timing issues remain open engineering issues.

Detailed report:
`asic/ihp_sg13g2/docs/BONDPAD_M3START_EXPERIMENT.md`

## 6. Experimental GDS identity

Validated full-chip GDS:
`runs/EXP_BONDPAD_M3START_FULL_20261223/final/gds/chip_top.gds`

SHA-256:
`61c07bd696130a13f20e0dd564db230cabb318fdf0b172fb8af0722a150acbc4`

## 7. Attribution and license

The generator is adapted from the IHP SG13G2 AMS chip-template:

`iic-jku/ihp-sg13g2-ams-chip-template`

Original generator:
`ip/sg13g2_ip__bondpad_70x70/script/bondpad.py`

Attribution and license retained in `script/bondpad.py`:

- Copyright 2026 Simon Dorrer and Harald Pretl
- SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1

## 8. Important limitation

Passing minimum DRC, LVS, antenna, and routing checks does not
constitute complete foundry signoff. The full IHP rule-set DRC still
reports 312 markers, and the whole-chip Magic and timing issues
remain documented above.

Do not treat this experimental macro as approved for fabrication
without the required design and foundry approvals.
