# LED-only board wrapper

Wrapper shared by the team on 7 December 2026: channel 3 drives LD3 like the other channels. It agrees with the board photographs in the report.

Build from the repository root:

    vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only

The constraint file is `constraints/boolean_led.xdc`: the one of the servo version without the `servo` pin.
