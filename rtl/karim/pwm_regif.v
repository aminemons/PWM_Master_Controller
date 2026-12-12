`timescale 1ns/1ps
module pwm_regif(input wire clk, rst_n, we,
    input wire [3:0] addr, input wire [15:0] wdata,
    input wire [4:0] status, output reg [15:0] rdata,
    output reg glob_en, comp_en, output reg [3:0] ch_en, ch_center,
    output reg [15:0] prescale, output reg [7:0] dead_time,
    output reg [15:0] period0, period1, period2, period3,
    output reg [15:0] duty0, duty1, duty2, duty3);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            glob_en   <= 1'b0;
            comp_en   <= 1'b0;
            ch_en     <= 4'd0;
            ch_center <= 4'd0;
            prescale  <= 16'd0;
            dead_time <= 8'd0;
            period0   <= 16'd1;
            period1   <= 16'd1;
            period2   <= 16'd1;
            period3   <= 16'd1;
            duty0     <= 16'd0;
            duty1     <= 16'd0;
            duty2     <= 16'd0;
            duty3     <= 16'd0;
        end else if (we) begin
            case (addr)
                4'h0: begin
                    glob_en   <= wdata[0];
                    comp_en   <= wdata[1];
                    ch_en     <= wdata[7:4];
                    ch_center <= wdata[11:8];
                end
                4'h1: prescale <= wdata;
                4'h2: dead_time <= wdata[7:0];
                4'h4: period0 <= wdata;
                4'h5: period1 <= wdata;
                4'h6: period2 <= wdata;
                4'h7: period3 <= wdata;
                4'h8: duty0 <= wdata;
                4'h9: duty1 <= wdata;
                4'hA: duty2 <= wdata;
                4'hB: duty3 <= wdata;
                default: ; // status is read-only; reserved writes ignored
            endcase
        end
    end
    // STATUS is a live view of the output pins.
    always @* begin
        case (addr)
            4'h0: rdata = {4'b0,ch_center,ch_en,2'b0,comp_en,glob_en};
            4'h1: rdata = prescale;
            4'h2: rdata = {8'b0,dead_time};
            4'h3: rdata = {11'b0,status};
            4'h4: rdata = period0;
            4'h5: rdata = period1;
            4'h6: rdata = period2;
            4'h7: rdata = period3;
            4'h8: rdata = duty0;
            4'h9: rdata = duty1;
            4'hA: rdata = duty2;
            4'hB: rdata = duty3;
            default: rdata = 16'd0;
        endcase
    end
endmodule
