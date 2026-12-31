`timescale 1ns/1ps
// Prints the samples drawn in the report figures (see make_waves.py).
module waves_tb;
    reg clk = 0; always #5 clk = ~clk;
    reg rst_n = 0, we = 0; reg [3:0] addr = 0; reg [15:0] wdata = 0;
    wire [15:0] rdata; wire [3:0] pwm_out; wire pwm0_n;
    pwm_master_controller dut (.clk(clk), .rst_n(rst_n), .we(we), .addr(addr), .wdata(wdata),
                               .rdata(rdata), .pwm_out(pwm_out), .pwm0_n(pwm0_n));
    task wr(input [3:0] a, input [15:0] d);
        begin @(negedge clk); addr = a; wdata = d; we = 1; @(negedge clk); we = 0; end
    endtask
    integer i, seen;
    initial begin
        repeat (3) @(negedge clk); rst_n = 1;
        // channel 1 edge-aligned, channel 2 center-aligned: P = 8, D = 3
        wr(5, 8); wr(6, 8); wr(9, 3); wr(10, 3); wr(0, 16'h0461);
        for (i = 0; i < 32; i = i + 1) begin
            seen = {dut.u_ch1.count, dut.u_ch2.count};
            @(negedge clk);
            $display("A %0d %0d %0d %0d %0d", i, seen[31:16], pwm_out[1], seen[15:0], pwm_out[2]);
        end
        // channel 0 complementary pair: P = 10, D = 5, dead-time = 2
        wr(0, 0); repeat (3) @(negedge clk);
        wr(4, 10); wr(8, 5); wr(2, 2); wr(0, 16'h0013);
        repeat (29) @(negedge clk);
        for (i = 0; i < 24; i = i + 1) begin
            @(negedge clk);
            $display("B %0d %0d %0d %0d %0d", i, dut.raw0, pwm_out[0], pwm0_n, dut.u_dt.remaining);
        end
        $finish;
    end
endmodule
