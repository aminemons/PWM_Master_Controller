# ASIC flow

Use `pwm_master_controller` as the ASIC top. Its ports expose the configuration bus and PWM outputs. The FPGA wrapper is specific to the demonstration board.

| Step | Status | Deliverable |
| --- | --- | --- |
| RTL and functional verification | Baseline from the team archive | RTL, three testbenches, archived results |
| Generic synthesis | Baseline from the team archive | Run `mkdir -p build && yosys -s synth.ys` from the repository root |
| Select PDK, standard-cell library and clock target | Pending | PDK revision, Liberty/LEF, timing and I/O constraints |
| Technology mapping and floorplan | Pending | Mapped netlist, timing report, die/core dimensions and PDN |
| Placement, clock tree and routing | Pending | Routed DEF, parasitics and timing reports |
| Physical verification and export | Pending | DRC/LVS results, setup/hold reports and GDSII |

Record the exact tool versions, commands, constraints and reports here as each stage runs. Establish the ASIC clock and I/O timing from the project requirements before timing closure.
