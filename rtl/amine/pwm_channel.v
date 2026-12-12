`timescale 1ns/1ps
module pwm_channel (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        tick,
    input  wire        en,
    input  wire        center_mode,
    input  wire [15:0] period,
    input  wire [15:0] duty,
    output reg         pwm
);
    reg [15:0] count;
    reg down;
    wire [15:0] last_count = period - 16'd1;
    wire [15:0] center_threshold = period - duty;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 16'd0;
            down  <= 1'b0;
            pwm   <= 1'b0;
        end else if (!en || period == 16'd0) begin
            count <= 16'd0;
            down  <= 1'b0;
            pwm   <= 1'b0;
        end else if (tick) begin
            // Compare the current count before advancing the counter.
            if (duty == 16'd0)
                pwm <= 1'b0;
            else if (duty >= period)
                pwm <= 1'b1;
            else if (center_mode)
                pwm <= (count >= center_threshold);
            else
                pwm <= (count < duty);

            if (!center_mode) begin
                down <= 1'b0;
                if (count >= last_count)
                    count <= 16'd0;
                else
                    count <= count + 16'd1;
            end else if (!down) begin
                if (count >= last_count) begin
                    // Hold the upper endpoint for the first downward tick.
                    count <= last_count;
                    down  <= 1'b1;
                end else begin
                    count <= count + 16'd1;
                end
            end else if (count == 16'd0) begin
                // Hold zero for the first upward tick.
                down <= 1'b0;
            end else begin
                count <= count - 16'd1;
            end
        end
    end
endmodule
