`timescale 1ns/1ps
module tb_amine_datapath;
    reg clk=0; always #5 clk=~clk;
    reg rst_n=0;
    reg en=0, center_mode=0, tick=1;
    reg [15:0] period=0, duty=0;
    wire pwm;
    reg pe=0; reg [15:0] prescale=0; wire ptick;
    integer checks = 0;
    pwm_channel ch (
        .clk(clk), .rst_n(rst_n), .tick(tick), .en(en), .center_mode(center_mode),
        .period(period), .duty(duty), .pwm(pwm)
    );
    pwm_prescaler pre (
        .clk(clk), .rst_n(rst_n), .en(pe), .prescale(prescale), .tick(ptick)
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

    task channel_case(input integer p,d,c);
        integer i, length, phase, highcount, expected;
        begin
            @(negedge clk); en=0; step();
            @(negedge clk); period=p; duty=d; center_mode=c; en=1; tick=1;
            length = c ? 2*p : p;
            if (length == 0)
                length = 1;
            highcount=0;
            for(i=0;i<2*length;i=i+1) begin
                phase=i%length;
                if(p==0 || d==0) expected=0;
                else if(d>=p) expected=1;
                else if(c) expected=(phase>=p-d && phase<p+d);
                else expected=(phase<d);
                step();
                check(pwm === expected[0],
                      $sformatf("channel p=%0d d=%0d c=%0d phase=%0d", p, d, c, phase));
                if(pwm) highcount=highcount+1;
            end
            check(highcount==((p==0)?0:2*(c?2:1)*((d>p)?p:d)),"high count");
        end
    endtask
    task divider_case(input integer div);
        integer i;
        begin
            @(negedge clk); pe=0; step();
            @(negedge clk); prescale=div; pe=1;
            for(i=0;i<3*(div+1);i=i+1) begin
                #1;
                check(ptick === ((i % (div+1)) == div), "prescaler tick phase");
                step();
                @(negedge clk);
            end
            pe=0; #1; check(ptick===0,"disabled prescaler");
        end
    endtask
    integer p,d,c;
    initial begin
        if ($test$plusargs("waves")) begin
            $dumpfile("pwm_amine.vcd");
            $dumpvars(0, tb_amine_datapath);
        end
        repeat(2) step(); @(negedge clk); rst_n=1;
        for(c=0;c<2;c=c+1) for(p=0;p<=12;p=p+1)
            for(d=0;d<=p+2;d=d+1) channel_case(p,d,c);
        channel_case(65535,1,0); channel_case(65535,65534,1);
        @(negedge clk); en=0; step();
        @(negedge clk); period=5; duty=2; center_mode=0; en=1; tick=1;
        step(); check(pwm===1,"first tick");
        @(negedge clk); tick=0; repeat(5) begin step(); check(pwm===1,"hold without tick"); end
        @(negedge clk); tick=1; step(); check(pwm===1,"second tick"); step(); check(pwm===0,"third tick");
        @(negedge clk); en=0; step(); check(pwm===0,"disabled channel");
        divider_case(0); divider_case(1); divider_case(7); divider_case(65535);
        @(negedge clk);
        en = 1;
        tick = 1;
        duty = 5;
        step();
        check(pwm === 1'b1, "active PWM before reset");
        @(negedge clk);
        rst_n = 0;
        #1;
        check(pwm === 1'b0, "asynchronous PWM reset");
        $display("PASS Amine datapath checks=%0d", checks);
        $finish;
    end
endmodule
