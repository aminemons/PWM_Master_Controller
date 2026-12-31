`timescale 1ns/1ps
module pwm_boolean_led_top (
    input  wire        clk,      // 100 MHz oscillator (F14)
    input  wire        btn_rst,  // BTN0 active-high reset (J2)
    input  wire [15:0] sw,       // 4 switches per channel: [3:0]=LD0, [7:4]=LD1, [11:8]=LD2, [15:12]=servo angle
    output wire [4:0]  led,      // LD[3:0]=pwm_out[3:0], LD[4]=pwm0_n
    output wire        servo     // servo connector 0 signal (M14): channel 3 at 50 Hz
);
    // 1. Async-assert, sync-deassert active-low reset
    reg [1:0] rst_sync = 2'b00;
    always @(posedge clk or posedge btn_rst) begin
        if (btn_rst)
            rst_sync <= 2'b00;
        else
            rst_sync <= {rst_sync[0], 1'b1};
    end
    wire rst_n = rst_sync[1];

    // 2. Synchronize all 16 mechanical slide switches into clk domain
    reg [15:0] sw_s1, sw_s2, sw_prev;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sw_s1 <= 16'd0;
            sw_s2 <= 16'd0;
        end else begin
            sw_s1 <= sw;
            sw_s2 <= sw_s1;
        end
    end

    // 3. Register-configuration sequencer
    localparam [3:0]
        S_DIS  = 4'd0,  S_W1   = 4'd1,  S_W2   = 4'd2,
        S_PRE  = 4'd3,  S_DT   = 4'd4,  S_P0   = 4'd5,
        S_P1   = 4'd6,  S_P2   = 4'd7,  S_P3   = 4'd8,
        S_D0   = 4'd9,  S_D1   = 4'd10, S_D2   = 4'd11,
        S_D3   = 4'd12, S_EN   = 4'd13, S_IDLE = 4'd14;

    reg [3:0]   state;
    reg         we;
    reg [3:0]   addr;
    reg [15:0]  wdata;
    wire [15:0] rdata;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state   <= S_DIS;
            we      <= 1'b0;
            addr    <= 4'h0;
            wdata   <= 16'd0;
            sw_prev <= 16'd0;
        end else begin
            case (state)
                // Disable controller and wait 2 clock cycles before configuring
                S_DIS: begin we <= 1'b1; addr <= 4'h0; wdata <= 16'h0000; state <= S_W1;  end
                S_W1:  begin we <= 1'b0; state <= S_W2;  end
                S_W2:  begin we <= 1'b0; state <= S_PRE; end

                // Shared prescaler (100 MHz / 100 = 1 MHz tick, 1 us per tick) and dead-time (100 ns)
                S_PRE: begin we <= 1'b1; addr <= 4'h1; wdata <= 16'd99;   state <= S_DT;  end
                S_DT:  begin we <= 1'b1; addr <= 4'h2; wdata <= 16'd10;   state <= S_P0;  end

                // Channels 0-2: period 960 ticks (~1.04 kHz) for the LEDs
                S_P0:  begin we <= 1'b1; addr <= 4'h4; wdata <= 16'd960;  state <= S_P1;  end
                S_P1:  begin we <= 1'b1; addr <= 4'h5; wdata <= 16'd960;  state <= S_P2;  end
                S_P2:  begin we <= 1'b1; addr <= 4'h6; wdata <= 16'd960;  state <= S_P3;  end
                // Channel 3: period 20000 ticks = 20 ms (50 Hz) for the servo
                S_P3:  begin we <= 1'b1; addr <= 4'h7; wdata <= 16'd20000; state <= S_D0; end

                // Channels 0-2: duty from the own 4-switch group (sw_group * 64)
                S_D0:  begin we <= 1'b1; addr <= 4'h8; wdata <= {6'd0, sw_s2[3:0],   6'd0}; state <= S_D1; end
                S_D1:  begin we <= 1'b1; addr <= 4'h9; wdata <= {6'd0, sw_s2[7:4],   6'd0}; state <= S_D2; end
                S_D2:  begin we <= 1'b1; addr <= 4'hA; wdata <= {6'd0, sw_s2[11:8],  6'd0}; state <= S_D3; end
                // Channel 3: servo pulse width in us = 1000 + sw_group * 64 (1.00 ms .. 1.96 ms)
                S_D3:  begin we <= 1'b1; addr <= 4'hB; wdata <= 16'd1000 + {6'd0, sw_s2[15:12], 6'd0}; state <= S_EN; end

                // Enable glob_en (bit 0), comp_en (bit 1), and all 4 channels (bits [7:4]) -> 0x00F3
                S_EN:  begin
                    we      <= 1'b1;
                    addr    <= 4'h0;
                    wdata   <= 16'h00F3;
                    sw_prev <= sw_s2;
                    state   <= S_IDLE;
                end

                // Watch for any switch movement and refresh DUTY0..DUTY3
                S_IDLE: begin
                    we <= 1'b0;
                    if (sw_s2 != sw_prev) begin
                        state <= S_D0;
                    end
                end
                default: state <= S_DIS;
            endcase
        end
    end
(* mark_debug = "true" *) wire [4:0] dbg_pwm = led;
    pwm_master_controller u_pwm (
        .clk     (clk),
        .rst_n   (rst_n),
        .we      (we),
        .addr    (addr),
        .wdata   (wdata),
        .rdata   (rdata),
        .pwm_out (led[3:0]),
        .pwm0_n  (led[4])
    );

    // Channel 3 also drives the servo connector (LD3 will flicker at 50 Hz)
    assign servo = led[3];
endmodule
