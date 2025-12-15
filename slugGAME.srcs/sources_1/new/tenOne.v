`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2025 02:46:20 AM
// Design Name: 
// Module Name: tenOne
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


        
// WORKS, muxes between the one and tens

module tenOne(
    input clk, 
    input reset,
    input [3:0] ones, 
    input [3:0] tens,
    output [6:0] seg, 
    output [3:0] an
);


    wire [15:0] q;

    countUD16L CNT ( .clk_i(clk), .up_i(1'b1),   .dw_i(1'b0) ,.ld_i(reset),  .Din_i(16'd0), .Q_o(q), .utc_o(),  .dtc_o());


    wire sel = q[12];   // toggles fast enough to multiplex

    wire [3:0] nib = sel ? tens : ones;

    assign an = sel ? 4'b1101 : 4'b1110;

    hex7seg HEX(.N_i(nib), .Seg_o(seg));

endmodule
