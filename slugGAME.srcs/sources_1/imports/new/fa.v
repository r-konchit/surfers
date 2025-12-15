`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/14/2025 02:07:10 PM
// Design Name: 
// Module Name: fa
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


module fa(
    input A_i, B_i, cin_i,
    output S_o, cout_o, ovfl_o
    );
    
    assign ovfl_o = 1'b0;
    
    assign S_o = A_i ^ B_i ^ cin_i;
    assign cout_o = ( A_i & B_i) | ( A_i & cin_i ) | ( B_i & cin_i);
    
endmodule
