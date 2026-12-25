# Technology selection — IHP SG13G2

## Decision

The project has selected the IHP SG13G2 open-source PDK as the initial target
technology for the PWM Master Controller full-chip exercise.

| Item | Selection |
|---|---|
| PDK | `ihp-sg13g2` |
| Core supply domain | Nominal 1.2 V |
| I/O supply domain | Nominal 3.3 V |
| Digital flow | LibreLane Chip |
| Synthesis | Yosys |
| Physical implementation | OpenROAD |
| Timing analysis | OpenSTA |
| Layout inspection | KLayout |

## Rationale

The IHP SG13G2 ecosystem provides standard-cell libraries, I/O pad cells,
physical abstracts, layout data, timing libraries, and an official LibreLane
full-chip template. The template demonstrates pad-ring configuration,
bondpad integration, power-pad instances, and top-level Chip-flow use.

## Revision control

The Makefile pins the PDK revision used by the upstream SG13G2 LibreLane
template when this workspace was prepared. Record the resolved PDK commit,
LibreLane revision, and all tool versions for every implementation run. Do not
change pins mid-run without recording the change and rerunning affected stages.

## Scope and qualification

This is an educational open-source implementation. Completing RTL-to-GDSII
and passing selected open-source checks must not be represented as foundry
manufacturing signoff or product qualification. Tapeout or manufacturing
requires review by the relevant foundry, shuttle, package, ESD, and reliability
authorities.

## References

- PDK: https://github.com/IHP-GmbH/IHP-Open-PDK
- Full-chip template: https://github.com/IHP-GmbH/ihp-sg13-librelane-template
- Digital flow guide: https://ihp-open-pdk-docs.readthedocs.io/en/latest/digital/librelane_full_chip.html
