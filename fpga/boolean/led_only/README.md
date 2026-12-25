# LED-only board wrapper

Wrapper shared by the team on 7 December 2026: channel 3 drives LD3 like the other channels. It agrees with the board photographs in the report.

To build it, use `fpga/boolean/build.tcl` with this file instead of `../pwm_boolean_led_top.v`, and remove the `servo` line from the XDC, because this version has no `servo` port.
