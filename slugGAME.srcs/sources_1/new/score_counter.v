`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 12:48:18 PM
// Design Name: 
// Module Name: score_counter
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

module score_counter(
    input clk, 
    input reset,
    input inc_pulse,
    output [3:0] ones_q,
    output [3:0] tens_q
);
    // current state
    wire [3:0] ones;
    wire [3:0] tens;
    assign ones_q = ones;
    assign tens_q = tens;

    // flags
    wire ones_is9 = (ones == 4'd9);
    wire tens_is9 = (tens == 4'd9);
    wire hold_99 = ones_is9 & tens_is9;
    wire inc_en = inc_pulse & ~hold_99;

    // next for ONES
    wire [3:0] ones_plus1 = ones + 4'd1;
    wire [3:0] ones_m0 = {4{inc_en & ~ones_is9}} & ones_plus1;
    wire [3:0] ones_m1 = {4{inc_en &  ones_is9}} & 4'd0;
    wire [3:0] ones_m2 = {4{~inc_en}} & ones;
    wire [3:0] ones_d = ones_m0 | ones_m1 | ones_m2;

    // carry to TENS
    wire carry_to10 = inc_en & ones_is9;

    // next for TENS
    wire [3:0] tens_plus1 = tens + 4'd1;
    
    wire [3:0] tens_m0 = {4{carry_to10 & ~tens_is9}} & tens_plus1;
    wire [3:0] tens_m1 = {4{carry_to10 & tens_is9}} & 4'd9; 
    wire [3:0] tens_m2 = {4{~carry_to10}} & tens;
    
    wire [3:0] tens_d = tens_m0 | tens_m1 | tens_m2;

    FDRE #(.INIT(1'b0)) o0(.C(clk), .R(reset), .CE(1'b1), .D(ones_d[0]), .Q(ones[0]));
    FDRE #(.INIT(1'b0)) o1(.C(clk), .R(reset), .CE(1'b1), .D(ones_d[1]), .Q(ones[1]));
    FDRE #(.INIT(1'b0)) o2(.C(clk), .R(reset), .CE(1'b1), .D(ones_d[2]), .Q(ones[2]));
    FDRE #(.INIT(1'b0)) o3(.C(clk), .R(reset), .CE(1'b1), .D(ones_d[3]), .Q(ones[3]));

    FDRE #(.INIT(1'b0)) t0(.C(clk), .R(reset), .CE(1'b1), .D(tens_d[0]), .Q(tens[0]));
    FDRE #(.INIT(1'b0)) t1(.C(clk), .R(reset), .CE(1'b1), .D(tens_d[1]), .Q(tens[1]));
    FDRE #(.INIT(1'b0)) t2(.C(clk), .R(reset), .CE(1'b1), .D(tens_d[2]), .Q(tens[2]));
    FDRE #(.INIT(1'b0)) t3(.C(clk), .R(reset), .CE(1'b1), .D(tens_d[3]), .Q(tens[3]));
    
    
endmodule