`timescale 1ns/1ps
module tb_pwm_master_controller;
    reg clk=0; always #5 clk=~clk;
    reg rst_n=0,we=0;
    reg [3:0] addr=0; reg [15:0] wdata=0;
    wire [15:0] rdata; wire [3:0] pwm_out; wire pwm0_n;
    integer checks=0;
    pwm_master_controller dut(.clk(clk),.rst_n(rst_n),.we(we),.addr(addr),.wdata(wdata),.rdata(rdata),.pwm_out(pwm_out),.pwm0_n(pwm0_n));
    task check(input logic ok,input string msg);
        begin checks=checks+1; if(ok !== 1'b1) $fatal(1,"%s at %0t",msg,$time); end
    endtask
    task step; begin @(posedge clk); #1; end endtask
    task wr(input [3:0] a,input [15:0] d);
        begin @(negedge clk); addr=a; wdata=d; we=1; step(); @(negedge clk); we=0; end
    endtask
    task rd(input [3:0] a,input [15:0] d);
        begin @(negedge clk); addr=a; #1; check(rdata===d,$sformatf("read %h expected %h got %h",a,d,rdata)); end
    endtask
    integer i,j;
    integer highs[0:3];
    task measure(input integer cycles,input integer h0,h1,h2,h3);
        begin
            for(j=0;j<4;j=j+1) highs[j]=0;
            for(i=0;i<cycles;i=i+1) begin
                step();
                for(j=0;j<4;j=j+1) if(pwm_out[j]===1'b1) highs[j]=highs[j]+1;
                check((^pwm_out)!==1'bx,"no unknown outputs");
            end
            check(highs[0]==h0,"channel 0 duty"); check(highs[1]==h1,"channel 1 duty");
            check(highs[2]==h2,"channel 2 duty"); check(highs[3]==h3,"channel 3 duty");
        end
    endtask
    always @(negedge clk) if(rst_n && pwm_out[0] && pwm0_n) $fatal(1,"overlap");
    initial begin
        $dumpfile("pwm_top.vcd"); $dumpvars(0,tb_pwm_master_controller);
        repeat(3) step(); @(negedge clk); rst_n=1;
        rd(0,0); rd(4,1); rd(3,0); check({pwm0_n,pwm_out}===5'b0,"reset pins");
        wr(1,1); rd(1,1); wr(2,16'hAB02); rd(2,2);
        wr(4,8); wr(5,4); wr(6,8); wr(7,8);
        wr(8,2); wr(9,2); wr(10,6); wr(11,8);
        rd(4,8); rd(5,4); rd(6,8); rd(7,8); rd(8,2); rd(9,2); rd(10,6); rd(11,8);
        wr(12,16'hffff); rd(12,0); wr(3,16'hffff); rd(3,0);
        wr(0,16'h00f1); rd(0,16'h00f1); repeat(40) step();
        measure(32,8,16,24,32); check(pwm0_n===0,"complement disabled");
        wr(0,0); repeat(3) step(); check({pwm0_n,pwm_out}===5'b0,"global disabled");
        wr(0,16'h0ff1); repeat(64) step(); measure(32,8,16,24,32);
        wr(0,0); repeat(3) step(); wr(0,16'h0021); repeat(16) step(); measure(32,0,16,0,0);
        wr(0,0); repeat(3) step(); wr(1,0); wr(4,10); wr(8,5); wr(2,2); wr(0,16'h0013);
        repeat(30) step();
        begin : comp_test
            integer hc,lc,bc;
            hc=0; lc=0; bc=0;
            for(i=0;i<20;i=i+1) begin
                step();
                case ({pwm_out[0],pwm0_n})
                    2'b10: hc=hc+1; 2'b01: lc=lc+1; 2'b00: bc=bc+1;
                    default: $fatal(1,"invalid complementary pair");
                endcase
            end
            check(hc==6 && lc==6 && bc==8,"deadtime 2 per transition, two frames");
        end
        @(negedge clk); addr=3; #1; check(rdata==={11'b0,pwm0_n,pwm_out},"status reflects pins");
        wr(0,0); repeat(3) step(); wr(4,0); wr(0,16'h0013); repeat(8) step(); check({pwm0_n,pwm_out}===5'b0,"period zero disables pair");
        wr(0, 0); wr(7, 1); wr(11, 1); wr(0, 16'h0081);
        repeat (3) step();
        check(pwm_out === 4'b1000, "channel 3 active before reset");
        @(negedge clk);
        rst_n = 0;
        #1;
        check({pwm0_n,pwm_out} === 5'b0, "async reset outputs");
        $display("PASS top checks=%0d",checks); $finish;
    end
endmodule
