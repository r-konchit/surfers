`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 05:58:25 PM
// Design Name: 
// Module Name: blink_divider6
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

module blink_divider6(
    input clk,
    input reset,
    input frame_pulse,
    output bit5
 );
  wire [5:0] q;
  wire [6:0] sum = {1'b0,q} + 7'd1;
  wire [5:0] d = frame_pulse ? sum[5:0] : q;
  
  
  // adds my frame for the flash shit:
  
  FDRE #(.INIT(1'b0)) b0(.C(clk),.R(reset),.CE(1'b1),.D(d[0]),.Q(q[0]));
  FDRE #(.INIT(1'b0)) b1(.C(clk),.R(reset),.CE(1'b1),.D(d[1]),.Q(q[1]));
  FDRE #(.INIT(1'b0)) b2(.C(clk),.R(reset),.CE(1'b1),.D(d[2]),.Q(q[2]));
  FDRE #(.INIT(1'b0)) b3(.C(clk),.R(reset),.CE(1'b1),.D(d[3]),.Q(q[3]));
  FDRE #(.INIT(1'b0)) b4(.C(clk),.R(reset),.CE(1'b1),.D(d[4]),.Q(q[4]));
  FDRE #(.INIT(1'b0)) b5(.C(clk),.R(reset),.CE(1'b1),.D(d[5]),.Q(q[5]));
  assign bit5 = q[5];
endmodule

