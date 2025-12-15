`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/26/2025 06:21:49 PM
// Design Name: 
// Module Name: lfsr
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module lfsr(
input clk_i,
output [7:0] q_o
);
//logic
  wire [7:0] q;
  // Maximal-length taps for 8-bit LFSR (new bit enters bit0)
  wire fb = q[7] ^ q[5] ^ q[4] ^ q[3];
  wire [7:0] d = { q[6:0], fb };   // shift left; insert feedback at bit0

  // Non-zero seed using INIT; CE tied high, R held low
  FDRE #(.INIT(1'b1)) q0 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[0]), .Q(q[0]));
  FDRE #(.INIT(1'b0)) q1 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[1]), .Q(q[1]));
  FDRE #(.INIT(1'b0)) q2 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[2]), .Q(q[2]));
  FDRE #(.INIT(1'b0)) q3 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[3]), .Q(q[3]));
  FDRE #(.INIT(1'b0)) q4 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[4]), .Q(q[4]));
  FDRE #(.INIT(1'b0)) q5 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[5]), .Q(q[5]));
  FDRE #(.INIT(1'b0)) q6 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[6]), .Q(q[6]));
  FDRE #(.INIT(1'b0)) q7 (.C(clk_i), .CE(1'b1), .R(1'b0), .D(d[7]), .Q(q[7]));

  assign q_o = q;

endmodule
