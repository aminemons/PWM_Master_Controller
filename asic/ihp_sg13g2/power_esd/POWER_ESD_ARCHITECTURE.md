# Power and ESD integration — initial architecture

## Supply domains

| Net | Nominal domain | Role |
|---|---|---|
| VDD | Core | Standard-cell core supply |
| VSS | Core return | Standard-cell core ground |
| IOVDD | I/O | I/O pad supply |
| IOVSS | I/O return | I/O pad ground |

The nominal integration convention is 1.2 V for the SG13G2 core domain and
3.3 V for the I/O domain. Verify allowed operating ranges, sequencing, and
current limits against the exact PDK revision and I/O-cell documentation.

Input pads translate signals from the external I/O domain to the core domain;
output pads translate core signals to the I/O domain. The SG13G2 I/O library
exposes four supply terminals on its pad cells: lowercase `vdd`, `vss`,
`iovdd`, and `iovss`.

The custom `librelane/pdn_cfg.tcl` therefore adds explicit case-sensitive
global connections from those pad terminals to the four distinct nets:
`vdd` -> `VDD`, `vss` -> `VSS`, `iovdd` -> `IOVDD`, and
`iovss` -> `IOVSS`. The two I/O supply nets are created as separate special
nets. This is logical/global pin connectivity; physical continuity through
the pad-ring geometry and bondpad connections must still be checked in the
implemented database and final layout.

## Initial power-pad counts

The wrapper currently instantiates 2 core VDD, 2 core VSS, 2 IOVDD, and 2
IOVSS pads. These counts are provisional. They are not based on extracted
current, package/bond-wire limits, IR-drop, latch-up, or ESD analysis.

## Core PDN

The initial PDN script builds a standard-cell grid and core ring using the
layers and geometry supplied by the selected PDK/LibreLane configuration.
The core ring is configured to connect to the core supply pads.

The I/O supply network is separate from the core PDN. IOVDD and IOVSS remain
distinct nets; they must not be shorted to VDD/VSS. The custom global-connect
rules bind all SG13G2 pad-cell supply terminals to their corresponding rail.
The actual metal continuity, pad-to-bondpad connection, and any required I/O
supply ring or straps remain implementation checks.

## ESD scope

IHP documents ESD protection structures in its SG13G2 I/O cells. This alone
does not prove that the assembled chip meets a particular HBM, CDM,
system-level, or product-specific ESD target.

Before claiming ESD compliance, review:
- the SG13G2 I/O library ESD recommendations;
- required rail-clamp and supply-to-supply discharge paths;
- all signal-pad and power-pad connections;
- package and board assumptions;
- latch-up and power-sequencing guidance;
- required ESD simulation or verification methodology.

No custom ESD clamp or diode network is invented in this preparation change.
Use only structures and connections supported by the selected PDK guidance.

## References

- I/O cell catalogue: https://ihp-open-pdk-docs.readthedocs.io/en/latest/contents/io_library/01_available_cells.html
- I/O pad pin interface: https://ihp-open-pdk-docs.readthedocs.io/en/latest/contents/io_library/04_pin_interface.html
- Output drive strengths: https://ihp-open-pdk-docs.readthedocs.io/en/latest/contents/io_library/02_drive_strength.html
- Full-chip template: https://github.com/IHP-GmbH/ihp-sg13-librelane-template
