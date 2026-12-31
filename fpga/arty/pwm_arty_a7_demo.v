`timescale 1ns/1ps
module pwm_arty_a7_demo (
    input  wire       clk100,
    input  wire       reset_btn,
    output wire [3:0] led,
    output wire [4:0] pwm_probe
);
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync = 2'b00;
    always @(posedge clk100 or posedge reset_btn) begin
        if (reset_btn)
            reset_sync <= 2'b00;
        else
            reset_sync <= {reset_sync[0], 1'b1};
    end
    wire rst_n = reset_sync[1];

    reg [3:0] step;
    reg [3:0] addr;
    reg [15:0] wdata;
    wire [3:0] pwm_out;
    wire pwm0_n;

    always @(posedge clk100 or negedge rst_n) begin
        if (!rst_n)
            step <= 4'd0;
        else if (step < 4'd11)
            step <= step + 1'b1;
    end

    // 100 MHz / 100 / 1000 = 1 kHz. Enable only after all writes.
    always @* begin
        case (step)
            4'd0:  {addr,wdata} = {4'h1,16'd99};
            4'd1:  {addr,wdata} = {4'h2,16'd20};
            4'd2:  {addr,wdata} = {4'h4,16'd1000};
            4'd3:  {addr,wdata} = {4'h5,16'd1000};
            4'd4:  {addr,wdata} = {4'h6,16'd1000};
            4'd5:  {addr,wdata} = {4'h7,16'd1000};
            4'd6:  {addr,wdata} = {4'h8,16'd250};
            4'd7:  {addr,wdata} = {4'h9,16'd500};
            4'd8:  {addr,wdata} = {4'hA,16'd750};
            4'd9:  {addr,wdata} = {4'hB,16'd900};
            4'd10: {addr,wdata} = {4'h0,16'h00F3};
            default: {addr,wdata} = 20'd0;
        endcase
    end

    pwm_master_controller core (
        .clk(clk100), .rst_n(rst_n), .we(rst_n && step < 4'd11),
        .addr(addr), .wdata(wdata), .rdata(),
        .pwm_out(pwm_out), .pwm0_n(pwm0_n)
    );

    assign led = pwm_out;
    assign pwm_probe = {pwm0_n, pwm_out};
endmodule
