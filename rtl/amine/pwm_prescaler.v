`timescale 1ns/1ps
module pwm_prescaler(input wire clk, rst_n, en,
                     input wire [15:0] prescale, output wire tick);
    reg [15:0] count;
    // Clock enable, not a generated clock. Divider = prescale + 1.
    assign tick = en && (count >= prescale);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) count <= 0;
        else if (!en || tick) count <= 0;
        else count <= count + 16'd1;
    end
endmodule
