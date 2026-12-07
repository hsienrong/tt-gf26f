/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

(* blackbox *) (* keep *)
module mux2_xbar_dual (
  `ifdef GL_TEST
  `ifdef USE_POWER_PINS
    inout VDD,
    inout VSS,
  `endif
  `endif
    // Challenge inputs
    input wire C_1,
    input wire C_2,
    input wire in_1,
    input wire in_2,
    // Outputs
    output wire out_1,
    output wire out_2
);
endmodule

module tt_um_puf_macro (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
  // Hotwire
  (* keep *)
  mux2_xbar_dual u_mux2_xbar_dual (
    `ifdef GL_TEST
    `ifdef USE_POWER_PINS
        .VDD(VPWR),
        .VSS(VGND),
    `endif
    `endif

    .C_1(ui_in[0]),
    .C_2(ui_in[1]),
    .in_1(ui_in[2]),
    .in_2(ui_in[3]),
    .out_1(uo_out[0]),
    .out_2(uo_out[1])
  );


  // All output pins must be assigned. If not used, assign to 0.
  assign uo_out[7:2]  = ui_in[7:2] + uio_in[7:2];  // Example: ou_out is the sum of ui_in and uio_in  
  assign uio_out = 0;
  assign uio_oe  = 0;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};

endmodule


