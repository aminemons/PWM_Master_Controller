# Simulation

| File | Content |
| --- | --- |
| `results.txt` | Archived results of every test |
| `tb_*_behav.wcfg` | Vivado waveform layouts, one for each testbench |
| `pwm_top.vcd` | Waveform of the integration test, opens in GTKWave |

Run from the repository root.

```bash
bash run_sim.sh                                          # Icarus Verilog: all tests, logs in build/
vivado -mode batch -source scripts/sim_vivado.tcl -log sim/xsim_console.txt -nojournal
```

The second command runs the three controller testbenches to the end in the Vivado simulator. Each one must print a line that starts with `PASS`. Commit `xsim_console.txt` as the simulation log.

Captures of the Vivado runs are in [`docs/images/vivado/`](../docs/images/vivado).
