# CAND1 report excerpts

Taken from the results dashboard that K. Abdelfatah published on 26 December 2026. Each file holds the last 60 lines at most of the original LibreLane report; its first line gives the run folder it comes from. [metrics.json](metrics.json) holds all metrics of CAND1 and of the run before it (`MAGIC_FLATPAD_M3START_CONT_20261226`).

| Check | Excerpt |
| --- | --- |
| Setup timing, Hold timing | [setup_timing.txt](reports/setup_timing.txt) |
| Max slew, Max capacitance | [max_slew.txt](reports/max_slew.txt) |
| Routing DRC | [routing_drc.txt](reports/routing_drc.txt) |
| Magic DRC | [magic_drc.txt](reports/magic_drc.txt) |
| KLayout DRC | [klayout_drc.txt](reports/klayout_drc.txt) |
| LVS | [lvs.txt](reports/lvs.txt) |
| Antenna | [antenna.txt](reports/antenna.txt) |
| Clock tree synthesis | [clock_tree_synthesis.txt](reports/clock_tree_synthesis.txt) |
| Clock skew (slow corner) | [clock_skew_slow_corner.txt](reports/clock_skew_slow_corner.txt) |
| IR drop | [ir_drop.txt](reports/ir_drop.txt) |
| Power (typical) | [power_typical.txt](reports/power_typical.txt) |
| Magic vs KLayout XOR | [magic_vs_klayout_xor.txt](reports/magic_vs_klayout_xor.txt) |
| Metal density | [metal_density.txt](reports/metal_density.txt) |

The main KLayout rules were run again on the released GDS, with a newer PDK revision, and found no violation: [klayout_drc_released_gds.txt](reports/klayout_drc_released_gds.txt). This answers the timestamp question in [SUMMARY.md](SUMMARY.md) for these rules.

## Worst setup paths (slow corner, 1.08 V, 125 °C)

| Path | Group | Slack (ns) |
| --- | --- | --- |
| `input_PAD[4]` to `output_PAD[1]` | in2out | 0.169 |
| `input_PAD[4]` to `output_PAD[10]` | in2out | 0.230 |
| `input_PAD[4]` to `output_PAD[2]` | in2out | 0.317 |
| `input_PAD[2]` to `output_PAD[11]` | in2out | 0.548 |
| `input_PAD[4]` to `output_PAD[9]` | in2out | 0.554 |
| `input_PAD[1]` to `_6532_` | in2reg | 2.689 |
| `_6387_` to `_6388_` | reg2reg | 2.882 |
| `_6440_` to `output_PAD[18]` | reg2out | 3.122 |
| `_6598_` to `_6456_` | reg2reg | 3.199 |
| `_6598_` to `_6442_` | reg2reg | 3.215 |

`input_PAD[4:1]` is `addr[3:0]` and `output_PAD[15:0]` is `rdata[15:0]`: the five worst paths are register reads that go through the chip without a flip-flop.
