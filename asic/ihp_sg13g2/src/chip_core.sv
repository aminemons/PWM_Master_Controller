// SPDX-License-Identifier: Apache-2.0
// Logical core wrapper: map the parallel pad buses to pwm_master_controller.
`default_nettype none
module chip_core (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [20:0] input_in,
    output wire [20:0] output_out
);
    wire        we;
    wire [3:0]  addr;
    wire [15:0] wdata;

    assign we    = input_in[0];
    assign addr  = input_in[4:1];
    assign wdata = input_in[20:5];

    // Asynchronous assertion; deassertion synchronized to the core clock.
    wire core_rst_n;
    reset_sync u_reset_sync (
        .clk(clk), .arst_n(rst_n), .srst_n(core_rst_n)
    );

    wire [15:0] rdata;
    wire [3:0] pwm_out;
    wire pwm0_n;

    pwm_master_controller u_pwm_master_controller (
        .clk(clk),
        .rst_n(core_rst_n),
        .we(we),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .pwm_out(pwm_out),
        .pwm0_n(pwm0_n)
    );

    assign output_out = {pwm0_n, pwm_out, rdata};
endmodule
`default_nettype wire
