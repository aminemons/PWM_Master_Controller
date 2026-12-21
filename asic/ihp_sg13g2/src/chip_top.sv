// SPDX-License-Identifier: Apache-2.0
// PWM Master Controller — SG13G2 full-chip I/O wrapper.
// Pad-cell aliases follow the official IHP SG13G2 LibreLane template.
// Signal-pad array ordering is documented in padframe/pinout.csv.
`default_nettype none
`ifdef PAD_sg13g2_io
`define sg13_IOPadIOVdd   sg13g2_IOPadIOVdd
`define sg13_IOPadIOVss   sg13g2_IOPadIOVss
`define sg13_IOPadVdd     sg13g2_IOPadVdd
`define sg13_IOPadVss     sg13g2_IOPadVss
`define sg13_IOPadIn      sg13g2_IOPadIn
`define sg13_IOPadOut4mA  sg13g2_IOPadOut4mA
`elsif PAD_sg13cmos5l_io
`define sg13_IOPadIOVdd   sg13cmos5l_IOPadIOVdd
`define sg13_IOPadIOVss   sg13cmos5l_IOPadIOVss
`define sg13_IOPadVdd     sg13cmos5l_IOPadVdd
`define sg13_IOPadVss     sg13cmos5l_IOPadVss
`define sg13_IOPadIn      sg13cmos5l_IOPadIn
`define sg13_IOPadOut4mA  sg13cmos5l_IOPadOut4mA
`endif

module chip_top #(
    parameter integer NUM_VDD_PADS = 2,
    parameter integer NUM_VSS_PADS = 2,
    parameter integer NUM_IOVDD_PADS = 2,
    parameter integer NUM_IOVSS_PADS = 2,
    parameter integer NUM_INPUT_PADS = 21,
    parameter integer NUM_OUTPUT_PADS = 21
) (
`ifdef USE_POWER_PINS
    inout wire IOVDD,
    inout wire IOVSS,
    inout wire VDD,
    inout wire VSS,
`endif
    inout wire clk_PAD,
    inout wire rst_n_PAD,
    inout wire [NUM_INPUT_PADS-1:0] input_PAD,
    inout wire [NUM_OUTPUT_PADS-1:0] output_PAD
);
    wire clk_PAD2CORE;
    wire rst_n_PAD2CORE;
    wire [NUM_INPUT_PADS-1:0] input_PAD2CORE;
    wire [NUM_OUTPUT_PADS-1:0] output_CORE2PAD;

    // Initial power-pad counts are provisional pending current, IR-drop,
    // package, bond-wire, and ESD review.
    generate
        for (genvar i = 0; i < NUM_IOVDD_PADS; i++) begin : iovdd_pads
            (* keep *) `sg13_IOPadIOVdd iovdd_pad (
`ifdef USE_POWER_PINS
                .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS)
`endif
            );
        end
        for (genvar i = 0; i < NUM_IOVSS_PADS; i++) begin : iovss_pads
            (* keep *) `sg13_IOPadIOVss iovss_pad (
`ifdef USE_POWER_PINS
                .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS)
`endif
            );
        end
        for (genvar i = 0; i < NUM_VDD_PADS; i++) begin : vdd_pads
            (* keep *) `sg13_IOPadVdd vdd_pad (
`ifdef USE_POWER_PINS
                .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS)
`endif
            );
        end
        for (genvar i = 0; i < NUM_VSS_PADS; i++) begin : vss_pads
            (* keep *) `sg13_IOPadVss vss_pad (
`ifdef USE_POWER_PINS
                .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS)
`endif
            );
        end
    endgenerate

    // Dedicated clock and active-low reset input pads.
    `sg13_IOPadIn clk_pad (
`ifdef USE_POWER_PINS
        .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS),
`endif
        .p2c(clk_PAD2CORE), .pad(clk_PAD)
    );
    `sg13_IOPadIn rst_n_pad (
`ifdef USE_POWER_PINS
        .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS),
`endif
        .p2c(rst_n_PAD2CORE), .pad(rst_n_PAD)
    );

    // input_PAD[0]=we, [4:1]=addr[3:0], [20:5]=wdata[15:0].
    generate
        for (genvar i = 0; i < NUM_INPUT_PADS; i++) begin : inputs
            `sg13_IOPadIn input_pad (
`ifdef USE_POWER_PINS
                .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS),
`endif
                .p2c(input_PAD2CORE[i]), .pad(input_PAD[i])
            );
        end
    endgenerate

    // output_PAD[15:0]=rdata, [19:16]=pwm_out, [20]=pwm0_n.
    // The 4 mA output pad is provisional until external load is specified.
    generate
        for (genvar i = 0; i < NUM_OUTPUT_PADS; i++) begin : outputs
            `sg13_IOPadOut4mA output_pad (
`ifdef USE_POWER_PINS
                .iovdd(IOVDD), .iovss(IOVSS), .vdd(VDD), .vss(VSS),
`endif
                .c2p(output_CORE2PAD[i]), .pad(output_PAD[i])
            );
        end
    endgenerate

    (* keep *) chip_core i_chip_core (
        .clk(clk_PAD2CORE),
        .rst_n(rst_n_PAD2CORE),
        .input_in(input_PAD2CORE),
        .output_out(output_CORE2PAD)
    );
endmodule
`default_nettype wire
