# Part I — System specification and architecture

## Objective

Design and verify a programmable, four-channel PWM controller for MNE303. Demonstrate the design on FPGA and use its RTL as the starting point for ASIC implementation.

## Architecture

The register interface stores global and channel settings. A shared prescaler produces a clock enable for the four channel counters. Each channel compares its counter with a programmable duty threshold and supports edge or center alignment. Channel 0 also provides a complementary output with programmable dead time. The ASIC top exposes the register interface directly. The FPGA demo writes a fixed configuration after reset for oscilloscope measurements.

## Verification

The repository contains datapath, register/dead-time, and integrated RTL testbenches. Report the simulation settings and observed results, then document the measured FPGA periods, duty cycles and complementary-output timing once hardware tests are complete.

## IEEE formatting

Use the conference template and the format specified by the course. See the [IEEE conference templates](https://events.ieee.org/planning-basics/ieee-conference-publications/publishing-information-for-ieee-conference-authors/#conference-paper-templates).
