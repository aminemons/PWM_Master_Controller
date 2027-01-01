# Preliminary pad placement

The generated instance names below must stay synchronized with
`src/chip_top.sv`, `librelane/config.yaml`, and `padframe/pinout.csv`.

| Side | Signal pads | Supply pads | Total |
|---|---:|---|---:|
| South | 11 (clock, reset, input indices 0–8) | VDD[0], VSS[0] | 13 |
| East | 12 (input indices 9–20) | IOVDD[0], IOVSS[0] | 14 |
| North | 11 (output indices 0–10) | VDD[1], VSS[1] | 13 |
| West | 10 (output indices 11–20) | IOVDD[1], IOVSS[1] | 12 |

Corner and filler cells are handled by the supported LibreLane pad-ring flow;
they are not included in the signal/power counts above.

## Required review before floorplan freeze

1. Confirm pad orientation and order in the generated pad-ring DEF/GDS.
2. Confirm bondpad alignment and seal-ring margins.
3. Check whether the selected flow/PDK requires extra corner, filler, or tie
   structures.
4. Validate supply-pad counts using core and I/O current estimates, package
   and bond-wire limits, IR-drop, and ESD requirements.
5. Revisit the 4 mA output-pad choice using the external load and edge-rate
   requirements.
6. Re-run a pinout consistency check after every interface change.
