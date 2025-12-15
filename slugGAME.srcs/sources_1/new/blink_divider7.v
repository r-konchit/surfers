`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 06:50:45 PM
// Design Name: 
// Module Name: blink_divider7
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

// blink_divider7.v  -  7-bit frame divider, expose bit6 (~60/128 ? 0.47 Hz at 60 fps)
`timescale 1ns / 1ps
module blink_divider7(
    input clk,
    input reset,
    input frame_pulse,
    output bit6
);
    wire [6:0] q;
    wire [7:0] sum = {1'b0, q} + 8'd1;    // width-safe +1
    wire [6:0] inc = sum[6:0];
    wire [6:0] d = frame_pulse ? inc : q;

    FDRE #(.INIT(1'b0)) b0 (.C(clk), .R(reset), .CE(1'b1), .D(d[0]), .Q(q[0]));
    FDRE #(.INIT(1'b0)) b1 (.C(clk), .R(reset), .CE(1'b1), .D(d[1]), .Q(q[1]));
    FDRE #(.INIT(1'b0)) b2 (.C(clk), .R(reset), .CE(1'b1), .D(d[2]), .Q(q[2]));
    FDRE #(.INIT(1'b0)) b3 (.C(clk), .R(reset), .CE(1'b1), .D(d[3]), .Q(q[3]));
    FDRE #(.INIT(1'b0)) b4 (.C(clk), .R(reset), .CE(1'b1), .D(d[4]), .Q(q[4]));
    FDRE #(.INIT(1'b0)) b5 (.C(clk), .R(reset), .CE(1'b1), .D(d[5]), .Q(q[5]));
    FDRE #(.INIT(1'b0)) b6 (.C(clk), .R(reset), .CE(1'b1), .D(d[6]), .Q(q[6]));

    assign bit6 = q[6];
endmodule

