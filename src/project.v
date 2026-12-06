/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

(* blackbox *) (* keep *)
module puf_macro (
    `ifdef USE_POWER_PINS
      inout vccd1,
      inout vssd1,
    `endif
    // Challenge inputs
    input wire C_0,
    input wire C_1,
    input wire C_2,
    input wire C_3,
    input wire C_4,
    input wire C_5,
    input wire C_6,
    input wire C_7,
    input wire C_8,
    input wire C_9,
    input wire C_10,
    input wire C_11,
    input wire C_12,
    input wire C_13,
    input wire C_14,
    input wire C_15,
    input wire C_16,
    input wire C_17,
    input wire C_18,
    input wire C_19,
    input wire C_20,
    input wire C_21,
    input wire C_22,
    input wire C_23,
    input wire C_24,
    input wire C_25,
    input wire C_26,
    input wire C_27,
    input wire C_28,
    input wire C_29,
    input wire C_30,
    input wire C_31,

    // Control inputs
    input wire launch,
    input wire launch_en,
    input wire debug_launch,
    input wire debug_launch_en_0,
    input wire debug_launch_en_1,

    // Outputs
    output wire Q_0_bar,
    output wire Q_0,
    output wire Q_1_bar,
    output wire Q_1,
    output wire Q_2_bar,
    output wire Q_2,
    output wire Q_3_bar,
    output wire Q_3,
    output wire Q_debug_bar,
    output wire Q_debug,
    output wire out_1_debug,
    output wire out_0_debug
);
endmodule

module tt_um_puf_macro (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,

    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,

    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    // ------------------------------------------------
    // Controller states
    // ------------------------------------------------

    localparam [1:0] IDLE         = 2'b00;
    localparam [1:0] LOAD_DISPLAY = 2'b01;
    localparam [1:0] EVALUATE     = 2'b10;

    reg [1:0] state;

    // ------------------------------------------------
    // 32-bit challenge register
    // ------------------------------------------------

    reg [31:0] challenge;

    wire lfsr_feedback;

    // Fibonacci LFSR feedback taps.
    assign lfsr_feedback =
        challenge[31] ^
        challenge[21] ^
        challenge[1]  ^
        challenge[0];

    // ------------------------------------------------
    // Macro control signals
    // ------------------------------------------------

    wire launch;
    wire launch_en;

    assign launch    = (state == EVALUATE) && ena;
    assign launch_en = ui_in[6];

    // ------------------------------------------------
    // PUF macro outputs
    // ------------------------------------------------

    wire Q_0;
    wire Q_1;
    wire Q_2;
    wire Q_3;

    wire Q_0_bar;
    wire Q_1_bar;
    wire Q_2_bar;
    wire Q_3_bar;

    wire Q_debug;
    wire Q_debug_bar;

    wire out_0_debug;
    wire out_1_debug;

    // ------------------------------------------------
    // Controller and challenge register
    // ------------------------------------------------

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= IDLE;

            // Nonzero seed: an all-zero LFSR cannot advance.
            challenge <= 32'h00000001;
        end
        else if (ena) begin

            case (state)

                IDLE: begin
                    // First STEP after reset:
                    // load challenge, keep launch LOW.
                    if (ui_in[7]) begin
                        challenge <= {
                            challenge[27:0],
                            ui_in[3:0]
                        };
                    end
                    else begin
                        // PRNG mode: advance LFSR once.
                        challenge <= {
                            challenge[30:0],
                            lfsr_feedback
                        };
                    end

                    state <= LOAD_DISPLAY;
                end

                LOAD_DISPLAY: begin
                    // Second STEP:
                    // hold challenge and launch PUF.
                    state <= EVALUATE;
                end

                EVALUATE: begin
                    // Next STEP:
                    // load next challenge and reset arbiters.
                    if (ui_in[7]) begin
                        challenge <= {
                            challenge[27:0],
                            ui_in[3:0]
                        };
                    end
                    else begin
                        challenge <= {
                            challenge[30:0],
                            lfsr_feedback
                        };
                    end

                    state <= LOAD_DISPLAY;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

    // ------------------------------------------------
    // Hard macro instance
    // ------------------------------------------------
    (* keep *)
    puf_macro u_puf_macro (
        `ifdef USE_POWER_PINS
            .VPWR(vccd1),
            .VGND(vssd1),
        `endif

        .C_0  (challenge[0]),
        .C_1  (challenge[1]),
        .C_2  (challenge[2]),
        .C_3  (challenge[3]),
        .C_4  (challenge[4]),
        .C_5  (challenge[5]),
        .C_6  (challenge[6]),
        .C_7  (challenge[7]),
        .C_8  (challenge[8]),
        .C_9  (challenge[9]),
        .C_10 (challenge[10]),
        .C_11 (challenge[11]),
        .C_12 (challenge[12]),
        .C_13 (challenge[13]),
        .C_14 (challenge[14]),
        .C_15 (challenge[15]),
        .C_16 (challenge[16]),
        .C_17 (challenge[17]),
        .C_18 (challenge[18]),
        .C_19 (challenge[19]),
        .C_20 (challenge[20]),
        .C_21 (challenge[21]),
        .C_22 (challenge[22]),
        .C_23 (challenge[23]),
        .C_24 (challenge[24]),
        .C_25 (challenge[25]),
        .C_26 (challenge[26]),
        .C_27 (challenge[27]),
        .C_28 (challenge[28]),
        .C_29 (challenge[29]),
        .C_30 (challenge[30]),
        .C_31 (challenge[31]),

        .launch             (launch),
        .launch_en          (launch_en),
        .debug_launch       (ui_in[4]),
        .debug_launch_en_0  (ui_in[5]),
        .debug_launch_en_1  (ui_in[6]),

        .Q_0                (Q_0),
        .Q_0_bar            (Q_0_bar),
        .Q_1                (Q_1),
        .Q_1_bar            (Q_1_bar),
        .Q_2                (Q_2),
        .Q_2_bar            (Q_2_bar),
        .Q_3                (Q_3),
        .Q_3_bar            (Q_3_bar),

        .Q_debug            (Q_debug),
        .Q_debug_bar        (Q_debug_bar),
        .out_0_debug        (out_0_debug),
        .out_1_debug        (out_1_debug)
    );

    // ------------------------------------------------
    // Shared bidirectional I/O: use as outputs
    // ------------------------------------------------

    assign uio_out = {
        4'b0000,
        Q_debug_bar,
        Q_debug,
        out_1_debug,
        out_0_debug
    };

    assign uio_oe = 8'b00001111;

    // ------------------------------------------------
    // Seven-segment display
    // Displays challenge nibble in LOAD_DISPLAY.
    // Displays arbiter response in EVALUATE.
    //
    // Segment order: {g,f,e,d,c,b,a}
    // Active LOW.
    // ------------------------------------------------

    wire [3:0] display_nibble;

    assign display_nibble =
        (state == EVALUATE)
        ? {Q_3, Q_2, Q_1, Q_0}
        : challenge[3:0];

    reg [6:0] segments;

    always @(*) begin
        case (display_nibble)
            4'h0: segments = 7'b1000000;
            4'h1: segments = 7'b1111001;
            4'h2: segments = 7'b0100100;
            4'h3: segments = 7'b0110000;
            4'h4: segments = 7'b0011001;
            4'h5: segments = 7'b0010010;
            4'h6: segments = 7'b0000010;
            4'h7: segments = 7'b1111000;
            4'h8: segments = 7'b0000000;
            4'h9: segments = 7'b0010000;
            4'hA: segments = 7'b0001000;
            4'hB: segments = 7'b0000011;
            4'hC: segments = 7'b1000110;
            4'hD: segments = 7'b0100001;
            4'hE: segments = 7'b0000110;
            4'hF: segments = 7'b0001110;
            default: segments = 7'b1111111;
        endcase
    end

    assign uo_out = {1'b1, segments};

endmodule






// module tt_um_example (
//     input  wire [7:0] ui_in,    // Dedicated inputs
//     output wire [7:0] uo_out,   // Dedicated outputs
//     input  wire [7:0] uio_in,   // IOs: Input path
//     output wire [7:0] uio_out,  // IOs: Output path
//     output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
//     input  wire       ena,      // always 1 when the design is powered, so you can ignore it
//     input  wire       clk,      // clock
//     input  wire       rst_n     // reset_n - low to reset
// );

//   // All output pins must be assigned. If not used, assign to 0.
//   assign uo_out  = ui_in + uio_in;  // Example: ou_out is the sum of ui_in and uio_in
//   assign uio_out = 0;
//   assign uio_oe  = 0;

//   // List all unused inputs to prevent warnings
//   wire _unused = &{ena, clk, rst_n, 1'b0};

// endmodule
