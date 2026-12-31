# Vivado reports

No report has been exported yet. The build script writes them here:

```bash
vivado -mode batch -source scripts/build_boolean.tcl -tclargs led_only
```

From a project that is already implemented, use the Tcl console of Vivado, opened at the repository root:

```tcl
open_run impl_1
report_utilization    -file fpga/reports/boolean_led_only_utilization.rpt
report_timing_summary -file fpga/reports/boolean_led_only_timing_summary.rpt
```

Then copy the values into [MEASUREMENTS.md](../MEASUREMENTS.md).
