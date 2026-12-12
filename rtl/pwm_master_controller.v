`timescale 1ns/1ps
module pwm_master_controller (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        we,
    input  wire [3:0]  addr,
    input  wire [15:0] wdata,
    output wire [15:0] rdata,
    output wire [3:0]  pwm_out,
    output wire        pwm0_n
);
    wire glob_en, comp_en, tick, raw0;
    wire [3:0] ch_en, ch_center, en;
    wire [7:0] dead_time;
    wire [15:0] prescale, period0, period1, period2, period3;
    wire [15:0] duty0, duty1, duty2, duty3;

    assign en = ch_en & {4{glob_en}};

    pwm_regif u_regif (
        .clk(clk), .rst_n(rst_n), .we(we), .addr(addr),
        .wdata(wdata), .status({pwm0_n, pwm_out}), .rdata(rdata),
        .glob_en(glob_en), .comp_en(comp_en), .ch_en(ch_en), .ch_center(ch_center),
        .prescale(prescale), .dead_time(dead_time),
        .period0(period0), .period1(period1), .period2(period2), .period3(period3),
        .duty0(duty0), .duty1(duty1), .duty2(duty2), .duty3(duty3)
    );

    pwm_prescaler u_presc (
        .clk(clk), .rst_n(rst_n), .en(glob_en), .prescale(prescale), .tick(tick)
    );

    pwm_channel u_ch0 (
        .clk(clk), .rst_n(rst_n), .tick(tick), .en(en[0]),
        .center_mode(ch_center[0]), .period(period0),
        .duty(duty0), .pwm(raw0)
    );

    pwm_channel u_ch1 (
        .clk(clk), .rst_n(rst_n), .tick(tick), .en(en[1]),
        .center_mode(ch_center[1]), .period(period1),
        .duty(duty1), .pwm(pwm_out[1])
    );

    pwm_channel u_ch2 (
        .clk(clk), .rst_n(rst_n), .tick(tick), .en(en[2]),
        .center_mode(ch_center[2]), .period(period2),
        .duty(duty2), .pwm(pwm_out[2])
    );

    pwm_channel u_ch3 (
        .clk(clk), .rst_n(rst_n), .tick(tick), .en(en[3]),
        .center_mode(ch_center[3]), .period(period3),
        .duty(duty3), .pwm(pwm_out[3])
    );

    pwm_deadtime u_dt (
        .clk(clk), .rst_n(rst_n), .en(en[0] && (period0 != 16'd0)),
        .comp_en(comp_en), .dead_time(dead_time), .pwm_in(raw0),
        .out_hi(pwm_out[0]), .out_lo(pwm0_n)
    );
endmodule
