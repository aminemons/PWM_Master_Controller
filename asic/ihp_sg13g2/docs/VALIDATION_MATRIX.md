# Validation matrix

Use this matrix for actual runs. Do not mark an item PASS only because GDSII
export completed.

| ID | Stage/check | Evidence | Status | Notes |
|---|---|---|---|---|
| V01 | Datapath RTL regression | Icarus log | Archived PASS; rerun required | Existing archive reports PASS |
| V02 | Control RTL regression | Icarus log | Archived PASS; rerun required | Existing archive reports PASS |
| V03 | Integrated RTL regression | Icarus log | Archived PASS; rerun required | Existing archive reports PASS |
| V04 | Generic synthesis | Yosys log/netlist | Archived baseline; rerun required | Existing archive reports 0 reported problems |
| V05 | Full-chip wrapper elaboration | Slang/Yosys log | NOT RUN | Validate IHP pad-cell models |
| V06 | Pad/pin mapping | Pad DEF + CSV audit | NOT RUN | 44 functional signals |
| V07 | Technology-mapped synthesis | Netlist + report | NOT RUN | SG13G2 standard-cell library |
| V08 | Floorplan and pad ring | DEF/GDS screenshot | NOT RUN | Geometry provisional |
| V09 | Core PDN | PDN report/GUI | NOT RUN | Core VDD/VSS |
| V10 | I/O supply connections | Connectivity report | NOT RUN | IOVDD/IOVSS |
| V11 | Placement | Placement report | NOT RUN | |
| V12 | CTS | CTS/timing report | NOT RUN | |
| V13 | Global/detailed routing | Routing reports | NOT RUN | |
| V14 | Parasitic extraction | SPEF | NOT RUN | |
| V15 | Post-route STA | Setup/hold reports | NOT RUN | |
| V16 | Full-chip DRC | DRC report | NOT RUN | Record deck/tool |
| V17 | Full-chip LVS | LVS report | NOT RUN | |
| V18 | Antenna | Antenna report | NOT RUN | |
| V19 | Density/seal ring | Density/seal-ring reports | NOT RUN | |
| V20 | Power integrity | IR-drop/current reports | NOT RUN | |
| V21 | ESD integration review | Written review/analysis | NOT RUN | No compliance claim without evidence |
| V22 | Final GDS inspection | KLayout screenshot + checksum | NOT RUN | |

For each run, record the Git commit, PDK revision, tool versions, command,
run directory, result, warnings, and report paths.
