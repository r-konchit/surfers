`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/15/2025 06:13:23 PM
// Design Name: 
// Module Name: countUD16L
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


module countUD16L(
    input clk_i,
    input up_i,
    input dw_i,
    input ld_i,
    input [15:0] Din_i,
    output [15:0] Q_o,
    output utc_o,
    output dtc_o
       );

    wire [3:0] Q0_o, Q1_o, Q2_o, Q3_o;
    wire up0, up1, up2, up3;
    wire dtc0_o, dtc1_o, dtc2_o, dtc3_o;

    countUDL4 counter0 (.clk_i(clk_i), .up_i(up_i), .dw_i(dw_i), .ld_i(ld_i), .Din_i(Din_i[3:0]), .Q_o(Q0_o), 
    .utc_o(up0), .dtc_o(dtc0_o));
    
    
    
    countUDL4 counter1 (.clk_i(clk_i), .up_i(up_i & up0), .dw_i(dw_i & dtc0_o), .ld_i(ld_i),
    .Din_i(Din_i[7:4]),  .Q_o(Q1_o), .utc_o(up1), .dtc_o(dtc1_o));
 
 
 
    countUDL4 counter2 (.clk_i(clk_i), .up_i(up_i & up0 & up1), .dw_i(dw_i & dtc0_o & dtc1_o), .ld_i(ld_i),
    .Din_i(Din_i[11:8]), .Q_o(Q2_o), .utc_o(up2), .dtc_o(dtc2_o));



    countUDL4 counter3 (.clk_i(clk_i), .up_i(up_i & up0 & up1 & up2),.dw_i(dw_i & dtc0_o & dtc1_o & dtc2_o), .ld_i(ld_i),
   .Din_i(Din_i[15:12]), .Q_o(Q3_o), .utc_o(up3), .dtc_o(dtc3_o));

    assign Q_o[3:0] = Q0_o;
    assign Q_o[7:4] = Q1_o;    
    assign Q_o[11:8] = Q2_o;
    assign Q_o[15:12] = Q3_o;
    
    assign utc_o = up3 & up2 & up1 & up0;
    assign dtc_o = dtc3_o & dtc2_o & dtc1_o & dtc0_o;
  
endmodule
