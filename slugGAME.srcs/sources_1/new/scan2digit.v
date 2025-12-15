`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 05:59:50 PM
// Design Name: 
// Module Name: scan2digit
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

// 2-digit 7-seg scanner (active-low anodes for AN1/AN0), FDRE timebase
module scan2digit(
    input clk, 
    input reset,
    input [3:0] ones, 
    input [3:0] tens,
    output [6:0] seg, 
    output [3:0] an
);
    wire [15:0] q;
    wire [15:0] inc = q + 16'h0001;
    wire [15:0] d = inc;

    FDRE #(.INIT(1'b0)) s0 (.C(clk), .R(reset), .CE(1'b1), .D(d[0]),  .Q(q[0]));
    FDRE #(.INIT(1'b0)) s1 (.C(clk), .R(reset), .CE(1'b1), .D(d[1]),  .Q(q[1]));
    FDRE #(.INIT(1'b0)) s2 (.C(clk), .R(reset), .CE(1'b1), .D(d[2]),  .Q(q[2]));
    FDRE #(.INIT(1'b0)) s3 (.C(clk), .R(reset), .CE(1'b1), .D(d[3]),  .Q(q[3]));
    FDRE #(.INIT(1'b0)) s4 (.C(clk), .R(reset), .CE(1'b1), .D(d[4]),  .Q(q[4]));
    FDRE #(.INIT(1'b0)) s5 (.C(clk), .R(reset), .CE(1'b1), .D(d[5]),  .Q(q[5]));
    FDRE #(.INIT(1'b0)) s6 (.C(clk), .R(reset), .CE(1'b1), .D(d[6]),  .Q(q[6]));
    FDRE #(.INIT(1'b0)) s7 (.C(clk), .R(reset), .CE(1'b1), .D(d[7]),  .Q(q[7]));
    FDRE #(.INIT(1'b0)) s8 (.C(clk), .R(reset), .CE(1'b1), .D(d[8]),  .Q(q[8]));
    FDRE #(.INIT(1'b0)) s9 (.C(clk), .R(reset), .CE(1'b1), .D(d[9]),  .Q(q[9]));
    FDRE #(.INIT(1'b0)) s10(.C(clk), .R(reset), .CE(1'b1), .D(d[10]), .Q(q[10]));
    FDRE #(.INIT(1'b0)) s11(.C(clk), .R(reset), .CE(1'b1), .D(d[11]), .Q(q[11]));
    FDRE #(.INIT(1'b0)) s12(.C(clk), .R(reset), .CE(1'b1), .D(d[12]), .Q(q[12]));
    FDRE #(.INIT(1'b0)) s13(.C(clk), .R(reset), .CE(1'b1), .D(d[13]), .Q(q[13]));
    FDRE #(.INIT(1'b0)) s14(.C(clk), .R(reset), .CE(1'b1), .D(d[14]), .Q(q[14]));
    FDRE #(.INIT(1'b0)) s15(.C(clk), .R(reset), .CE(1'b1), .D(d[15]), .Q(q[15]));

    // select digit using q[12]
    wire sel = q[12];
    wire [3:0] nib_ones = {4{~sel}} & ones;
    wire [3:0] nib_tens = {4{ sel}} & tens;
    wire [3:0] nib = nib_ones | nib_tens;

    wire [3:0] an_ones = {4{~sel}} & 4'b1110;  // AN0 active
    wire [3:0] an_tens = {4{ sel}} & 4'b1101;  // AN1 active
    assign an = an_ones | an_tens;

    // existing hex->7seg (active-low) module from your lab
    hex7seg HEX(.N_i(nib), .Seg_o(seg));
endmodule   