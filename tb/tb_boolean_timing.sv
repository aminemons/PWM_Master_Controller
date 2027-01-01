`timescale 1ns/1ps
// Measures the pin timing of the LED-only Boolean wrapper in simulation (100 MHz clock).
// Gives the values to compare with an oscilloscope; see fpga/MEASUREMENTS.md.
module tb_boolean_timing;
    reg clk = 0; always #5 clk = ~clk;
    reg btn = 1;
    reg [15:0] sw = 0;
    wire [4:0] led;
    integer checks = 0;
    pwm_boolean_led_top dut (.clk(clk), .btn_rst(btn), .sw(sw), .led(led));

    task check(input logic ok, input string msg);
        begin checks = checks + 1; if (ok !== 1'b1) $fatal(1, "%s @ %0t", msg, $time); end
    endtask

    realtime r0, f0, r1, r4, f4;
    initial begin
        repeat (5) @(posedge clk);
        @(negedge clk) btn = 0;

        sw = 16'h0008;                       // SW3 only
        repeat (2) @(posedge led[0]);        // skip the frame in which the switch changed
        r0 = $realtime;
        @(negedge led[0]) f0 = $realtime;
        @(posedge led[4]) r4 = $realtime;
        @(negedge led[4]) f4 = $realtime;
        @(posedge led[0]) r1 = $realtime;
        $display("SW3        LD0 period    %0.3f us", (r1 - r0) / 1e3);
        $display("SW3        LD0 high      %0.3f us", (f0 - r0) / 1e3);
        $display("SW3        LD4 high      %0.3f us", (f4 - r4) / 1e3);
        $display("SW3        both low      %0.0f ns after LD0, %0.0f ns after LD4", r4 - f0, r1 - f4);
        check(r1 - r0 == 960000.0, "LD0 period");
        check(f0 - r0 == 511900.0, "LD0 high time");
        check(f4 - r4 == 447900.0, "LD4 high time");
        check(r4 - f0 == 100.0 && r1 - f4 == 100.0, "dead-time");

        sw = 16'h0080;                       // SW7 only
        repeat (2) @(posedge led[1]);
        r0 = $realtime;
        @(negedge led[1]) f0 = $realtime;
        @(posedge led[1]) r1 = $realtime;
        $display("SW7        LD1 high      %0.3f us, period %0.3f us", (f0 - r0) / 1e3, (r1 - r0) / 1e3);
        check(f0 - r0 == 512000.0 && r1 - r0 == 960000.0, "LD1 timing");

        sw = 16'h000F;                       // SW0 to SW3
        #2_000_000 fork : on
            begin #1_000_000; check(led[0] && !led[4], "LD0 on, LD4 off"); disable on; end
            @(led[0], led[4]) $fatal(1, "LD0 or LD4 moved with SW0 to SW3 on");
        join
        $display("SW0-SW3    LD0 on, LD4 off for one frame");

        sw = 16'h0000;
        #2_000_000 fork : off
            begin #1_000_000; check(!led[0] && led[4], "LD0 off, LD4 on"); disable off; end
            @(led[0], led[4]) $fatal(1, "LD0 or LD4 moved with all switches off");
        join
        $display("all off    LD0 off, LD4 on for one frame");
        $display("PASS board timing checks=%0d", checks);
        $finish;
    end
endmodule
