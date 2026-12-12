`timescale 1ns/1ps
module tb_karim_control;
    reg clk=0; always #5 clk=~clk;
    reg rst_n=0;
    reg de = 0, comp = 0, raw = 0;
    reg [7:0] dead = 0;
    wire hi, lo;

    reg we = 0;
    reg [3:0] addr = 0;
    reg [15:0] wdata = 0;
    reg [4:0] status = 0;
    wire [15:0] rdata, prescale;
    wire glob_en, comp_en;
    wire [3:0] ch_en, ch_center;
    wire [7:0] dead_time;
    wire [15:0] period0, period1, period2, period3;
    wire [15:0] duty0, duty1, duty2, duty3;
    integer checks = 0;

    pwm_deadtime dt (
        .clk(clk), .rst_n(rst_n), .en(de), .comp_en(comp), .pwm_in(raw),
        .dead_time(dead), .out_hi(hi), .out_lo(lo)
    );
    pwm_regif regif (
        .clk(clk), .rst_n(rst_n), .we(we), .addr(addr), .wdata(wdata),
        .status(status), .rdata(rdata), .glob_en(glob_en), .comp_en(comp_en),
        .ch_en(ch_en), .ch_center(ch_center), .prescale(prescale), .dead_time(dead_time),
        .period0(period0), .period1(period1), .period2(period2), .period3(period3),
        .duty0(duty0), .duty1(duty1), .duty2(duty2), .duty3(duty3)
    );

    task check(input logic ok, input string msg);
        begin
            checks = checks + 1;
            if (ok !== 1'b1)
                $fatal(1, "%s @ %0t", msg, $time);
        end
    endtask
    task step;
        @(posedge clk);
        #1;
    endtask

    task wr(input [3:0] a, input [15:0] d);
        @(negedge clk);
        addr = a;
        wdata = d;
        we = 1;
        step();
        @(negedge clk);
        we = 0;
    endtask

    task rd(input [3:0] a, input [15:0] d);
        @(negedge clk);
        addr = a;
        #1;
        check(rdata === d, $sformatf("read %h expected %h got %h", a, d, rdata));
    endtask

    task dt_check(input logic eh,el);
        begin step(); check({hi,lo}==={eh,el},"deadtime pair"); end
    endtask
    task dead_case(input integer n);
        integer i;
        begin
            @(negedge clk); de=0; dt_check(0,0);
            @(negedge clk); de=1; comp=1; raw=0; dead=n;
            for(i=0;i<n;i=i+1) dt_check(0,0);
            dt_check(0,1);
            @(negedge clk); raw=1;
            for(i=0;i<n;i=i+1) dt_check(0,0);
            dt_check(1,0);
            @(negedge clk); raw=0;
            for(i=0;i<n;i=i+1) dt_check(0,0);
            dt_check(0,1);
            @(negedge clk); comp=0; raw=1; dt_check(1,0);
        end
    endtask
    always @(negedge clk)
        if (rst_n && hi && lo)
            $fatal(1, "Complementary outputs overlap");

    initial begin
        $dumpfile("pwm_karim.vcd");
        $dumpvars(0, tb_karim_control);
        repeat (2) step();
        @(negedge clk);
        rst_n = 1;
        rd(4'h0, 16'h0000);
        rd(4'h4, 16'd1);
        rd(4'h8, 16'd0);
        wr(4'h0, 16'hFA5F);
        rd(4'h0, 16'h0A53);
        check({ch_center, ch_en, comp_en, glob_en} === {4'hA, 4'h5, 2'b11},
              "CTRL fields wired to output ports");
        wdata = 16'd0;
        step();
        rd(4'h0, 16'h0A53);
        wr(4'h1, 16'hCAFE);
        wr(4'h2, 16'hAB30);
        check({prescale, dead_time} === 24'hCAFE30, "timing registers drive ports");
        rd(4'h2, 16'h0030);
        status = 5'b10110;
        wr(4'h3, 16'hFFFF);
        rd(4'h3, 16'h0016);
        wr(4'hF, 16'hFFFF);
        rd(4'hF, 16'h0000);

        dead_case(0);
        dead_case(1);
        dead_case(2);
        dead_case(255);
        // Change the request while the blanking timer is running.
        @(negedge clk); de=0; dt_check(0,0);
        @(negedge clk); de=1; comp=1; raw=1; dead=3; dt_check(0,0);
        @(negedge clk); raw=0; repeat (3) dt_check(0,0); dt_check(0,1);
        @(negedge clk);
        rst_n = 0;
        #1;
        check({hi, lo, glob_en, comp_en} === 4'b0, "asynchronous control reset");
        $display("PASS Karim control checks=%0d", checks);
        $finish;
    end
endmodule
