# ASIC implementation

The project uses `pwm_master_controller` as the digital ASIC core.

## Selected target

The team selected **IHP SG13G2** for a **full-chip educational implementation**:
standard-cell core, 44 functional signal pads, core/I/O power and ground pads,
bondpads, pad-ring assembly, core PDN, ESD-aware I/O integration review,
physical verification, and GDSII export.

Workspace: [asic/ihp_sg13g2](ihp_sg13g2/README.md).

## Current status

| Stage | Status | Deliverable |
|---|---|---|
| RTL and functional verification | Existing baseline | RTL, three testbenches, archived results |
| Generic synthesis | Existing baseline; rerun required | Generic netlist and Yosys report |
| SG13G2 workspace | Preparation files added | Nix environment and pinned PDK setup |
| Full-chip wrapper | Initial wrapper added; not yet simulated | Pad-level top and logical core wrapper |
| Pad mapping | Initial 44-signal map added | Pinout CSV and pad-side lists |
| Technology mapping | Not run | SG13G2 mapped netlist |
| Floorplan and core PDN | Provisional configuration only | Die/core, PDN and pad-ring reports |
| Placement, CTS and routing | Not run | Routed DEF, SPEF and timing reports |
| Physical verification | Not run | DRC/LVS/antenna/density results |
| Full-chip export | Not run | Final GDSII |

The presence of source/configuration files does not prove that the flow has
executed successfully. Geometry, output drive, and supply-pad counts must be
validated against the PDK and measured design requirements.

See the [IHP SG13G2 workspace README](ihp_sg13g2/README.md).
