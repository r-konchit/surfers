`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/14/2025 10:48:01 AM
// Design Name: 
// Module Name: countUDL4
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



module countUDL4(
    input        clk_i,
    input        up_i,
    input        dw_i,
    input        ld_i,
    input  [3:0] Din_i,
    output [3:0] Q_o,
    output       utc_o,
    output       dtc_o
);
  // current state
  wire q0, q1, q2, q3;
  assign Q_o[0] = q0;
  assign Q_o[1] = q1;
  assign Q_o[2] = q2;
  assign Q_o[3] = q3;

  // one hot operation selects
  wire LOAD =  ld_i;                      
  wire goUP = ~ld_i & up_i & ~dw_i;     
  wire DOWN = ~ld_i & dw_i & ~up_i;     

  wire clear  = (goUP | DOWN);      
  wire d = DOWN;
  
  wire x0 = q0 ^ d;           
  wire x1 = q1 ^ d;            
  wire x2 = q2 ^ d;

  // for EACH bit
  // 0 toggles on ANYTHING
  wire t0 = clear;             // LSB IS FOR every count
  wire t1 = clear & x0;     // CARRY into bit1
  wire t2 = clear & x0 & x1;      // CARRIES INTO ANY
  wire t3 = clear & x0 & x1 & x2;

    // MUX
  wire d0 = (LOAD & Din_i[0]) | ((~LOAD) & ( (t0 & ~q0) | ((~t0) & q0)));
  
  wire d1 = (LOAD & Din_i[1]) | ((~LOAD) & ( (t1 & ~q1) | ((~t1) & q1)));
  
   wire d2 = (LOAD & Din_i[2]) | ((~LOAD) & ( (t2 & ~q2) | ((~t2) & q2)));
 
  wire d3 = (LOAD & Din_i[3]) | ((~LOAD) & ( (t3 & ~q3) | ((~t3) & q3)));
  
  

  FDRE #(.INIT(1'b0)) ff0 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(d0), .Q(q0));
  
  FDRE #(.INIT(1'b0)) ff1 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(d1), .Q(q1));
  
  FDRE #(.INIT(1'b0)) ff2 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(d2), .Q(q2));
  
  FDRE #(.INIT(1'b0)) ff3 (.C(clk_i), .R(1'b0), .CE(1'b1), .D(d3), .Q(q3));

  // ripple:
  assign utc_o =  q3 &  q2 &  q1 &  q0; //  1111
  assign dtc_o = ~q3 & ~q2 & ~q1 & ~q0; //  0000
  
endmodule

