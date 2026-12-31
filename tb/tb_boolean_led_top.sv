`timescale 1ns/1ps
// Self-checking test of the Boolean board wrapper (switches -> LEDs / servo).
//   default            : fpga/boolean/pwm_boolean_led_top.v (channel 3 = 50 Hz servo)
//   -DLED_ONLY         : fpga/boolean/led_only/pwm_boolean_led_top.v (channel 3 = LED)
//   vvp ... +servo=<n> : measure the servo pulse for SW[15:12] = n instead
module tb_boolean_led_top;
    localparam integer TICK  = 100;        // PRESCALE + 1
    localparam integer FRAME = 960 * TICK; // LED frame in clock cycles
    localparam integer DT    = 10;         // dead-time in clock cycles

    reg clk = 0; always #5 clk = ~clk;
    reg btn = 1;
    reg [15:0] sw = 0;
    wire [4:0] led;
    integer checks = 0;

`ifdef LED_ONLY
    pwm_boolean_led_top dut (.clk(clk), .btn_rst(btn), .sw(sw), .led(led));
`else
    wire servo;
    pwm_boolean_led_top dut (.clk(clk), .btn_rst(btn), .sw(sw), .led(led), .servo(servo));
`endif

    task check(input logic ok, input string msg);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) $fatal(1, "%s @ %0t", msg, $time);
        end
    endtask

    always @(negedge clk)
        if (led[0] && led[4]) $fatal(1, "complementary overlap @ %0t", $time);

    integer hi [0:4];
    integer i, j, n;
    // One steady-state frame: count the high cycles of every LED.
    task setting(input [15:0] value);
        integer n0, eh, el;
        begin
            @(negedge clk) sw = value;
            repeat (FRAME + 50) @(posedge clk);
            for (j = 0; j < 5; j = j + 1) hi[j] = 0;
            for (i = 0; i < FRAME; i = i + 1) begin
                @(negedge clk);
                for (j = 0; j < 5; j = j + 1) if (led[j] === 1'b1) hi[j] = hi[j] + 1;
            end
            n0 = value[3:0];
            eh = (n0 == 0) ? 0 : (n0 == 15) ? FRAME : n0*64*TICK - DT;
            el = (n0 == 0) ? FRAME : (n0 == 15) ? 0 : FRAME - n0*64*TICK - DT;
            check(hi[0] == eh, "LD0 high time");
            check(hi[4] == el, "LD4 high time");
            check(hi[1] == value[7:4]*64*TICK,  "LD1 high time");
            check(hi[2] == value[11:8]*64*TICK, "LD2 high time");
`ifdef LED_ONLY
            check(hi[3] == value[15:12]*64*TICK, "LD3 high time");
            $display("SW=%h  LD3=%5.1f", value, 100.0*hi[3]/FRAME);
`endif
            $display("SW=%h  high %%: LD0=%5.1f LD1=%5.1f LD2=%5.1f LD4=%5.1f", value,
                100.0*hi[0]/FRAME, 100.0*hi[1]/FRAME, 100.0*hi[2]/FRAME,
                100.0*hi[4]/FRAME);
        end
    endtask

    realtime t0, t1, t2;
    initial begin
        repeat (5) @(posedge clk);
        check(led === 5'b0, "outputs low in reset");
`ifndef LED_ONLY
        if ($value$plusargs("servo=%d", n)) begin
            sw = n << 12;
            @(negedge clk) btn = 0;
            @(posedge servo) t0 = $realtime;
            @(negedge servo) t1 = $realtime;
            @(posedge servo) t2 = $realtime;
            check(t1 - t0 == (1000 + 64*n) * 1000.0, "servo pulse width");
            check(t2 - t0 == 20.0e6, "servo period");
            $display("PASS servo n=%0d pulse=%0.3f ms period=%0.1f ms checks=%0d",
                     n, (t1-t0)/1e6, (t2-t0)/1e6, checks);
            $finish;
        end
`endif
        @(negedge clk) btn = 0;
        // Settings visible in the board photographs, then all channels off.
        setting(16'h0003);
        setting(16'h0006);
        setting(16'h0008);
        setting(16'h000F);
        setting(16'h0007);
        setting(16'h600F);
        setting(16'h660F);
        setting(16'h0000);
        $display("PASS boolean wrapper checks=%0d", checks);
        $finish;
    end
endmodule
