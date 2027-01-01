# Full-chip implementation plan

| ID | Work package | Main output | Entry condition |
|---|---|---|---|
| WP0 | Tool/PDK environment | Reproducible Nix and PDK environment | Host OS and Nix prerequisites known |
| WP1 | RTL baseline | Passing team regression and synthesis baseline | RTL handoff frozen |
| WP2 | Chip wrapper | Pad-level top and logical core wrapper | Pin map reviewed |
| WP3 | I/O and padframe | Pad ring, bondpads, corner/filler cells | Pad-cell choice validated |
| WP4 | Power/ESD | Core PDN and I/O supply/ESD integration review | Power domains agreed |
| WP5 | Core physical design | Floorplan, placement, CTS, routing | Mapped netlist and constraints |
| WP6 | Full-chip assembly | Integrated die GDSII | Core and padframe views available |
| WP7 | Physical verification | DRC, LVS, antenna, density and timing reports | GDS and netlist generated |
| WP8 | Documentation/demo | IEEE section, evidence, final presentation | Results reproducible |

## Stage gates

### Gate A — Environment validated
- Nix development shell opens.
- PDK checkout matches the recorded revision.
- LibreLane, Yosys, OpenROAD, OpenSTA, KLayout and Icarus versions recorded.
- The official IHP reference template completes its baseline flow.

### Gate B — RTL and wrapper validated
- Existing team simulation passes.
- Top-level hierarchy resolves without missing modules.
- The 44 functional signal mappings match `padframe/pinout.csv`.
- Reset assertion/release behavior is simulated and reviewed.
- No unintended latches, black boxes, or unexplained synthesis warnings remain.

### Gate C — Physical implementation validated
- Technology mapping uses the intended SG13G2 library.
- Die/core dimensions are recalculated from actual pad geometry and synthesis
  area; the initial geometry in config.yaml is not frozen.
- Core PDN connects to core supply pads.
- I/O pad supplies and IOVDD/IOVSS paths meet PDK integration rules.
- Placement, CTS and detailed routing complete with logs archived.

### Gate D — Full-chip checks reviewed
- Full-chip GDSII is generated and inspected in KLayout.
- DRC, LVS, antenna and density checks are run where supported.
- Setup/hold timing is reviewed after CTS and after routing with extracted
  parasitics.
- Skipped, unsupported, waived, or failing checks are explicitly listed.
- Power-integrity and ESD claims match the analyses actually performed.

## Initial timing assumption

The SDC uses a provisional 10 ns clock period (100 MHz), based on the
existing FPGA demonstration's 100 MHz input clock. Confirm whether the ASIC
project must use the same target. Input/output delays and loads must be
replaced with agreed interface assumptions before timing closure.

## Change control

Changes to RTL, port order, pad type, output drive, supply-pad count, clock
target, PDK revision, or LibreLane revision require a Git commit, an updated
decision record, and rerunning affected tests/implementation stages.
