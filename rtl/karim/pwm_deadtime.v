`timescale 1ns/1ps
module pwm_deadtime (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire       comp_en,
    input  wire       pwm_in,
    input  wire [7:0] dead_time,
    output reg        out_hi,
    output reg        out_lo
);
    reg pending;
    reg valid;
    reg [7:0] remaining;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pending   <= 1'b0;
            valid     <= 1'b0;
            remaining <= 8'd0;
            out_hi    <= 1'b0;
            out_lo    <= 1'b0;
        end else if (!en) begin
            pending   <= 1'b0;
            valid     <= 1'b0;
            remaining <= 8'd0;
            out_hi    <= 1'b0;
            out_lo    <= 1'b0;
        end else if (!comp_en) begin
            pending   <= 1'b0;
            valid     <= 1'b0;
            remaining <= 8'd0;
            out_hi    <= pwm_in;
            out_lo    <= 1'b0;
        end else if (!valid || pending != pwm_in) begin
            // A new request restarts the blanking interval in system clocks.
            pending   <= pwm_in;
            valid     <= 1'b1;
            remaining <= dead_time;
            if (dead_time == 8'd0) begin
                out_hi <= pwm_in;
                out_lo <= !pwm_in;
            end else begin
                out_hi <= 1'b0;
                out_lo <= 1'b0;
            end
        end else if (remaining > 8'd1) begin
            remaining <= remaining - 8'd1;
            out_hi    <= 1'b0;
            out_lo    <= 1'b0;
        end else begin
            remaining <= 8'd0;
            out_hi    <= pending;
            out_lo    <= !pending;
        end
    end
endmodule
