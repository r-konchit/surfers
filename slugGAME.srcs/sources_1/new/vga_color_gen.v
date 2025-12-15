`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2025 10:20:04 PM
// Design Name: 
// Module Name: vga_color_gen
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

module vga_color_gen(
    input [9:0] hcount,
    input [9:0] vcount,
    input active_region,
    input [9:0] slug_x,
    input slug_hovering,
    input hover_flash,      
    input gameover_flash,
    input [7:0] energy,

    input in_train_left,
    input in_train_mid,
    input in_train_right,

    input collide_any,     
    input slug_dead,  
    input zero_and_btnu, // SHOULD NOW WORK THIS ISNT UR PROBLEM DONT TOUCH

    output [3:0] vgaRed,
    output [3:0] vgaGreen,
    output [3:0] vgaBlue
);

    wire [9:0] slug_y = 10'd360;
    wire [9:0] slug_size = 10'd16;
    wire [9:0] slug_right = slug_x + slug_size;
    wire [9:0] slug_bottom = slug_y + slug_size;

    wire in_border = (hcount < 10'd8)|(hcount >= 10'd632) | (vcount < 10'd8) |(vcount >= 10'd472);

    wire in_slug = (hcount >= slug_x) & (hcount < slug_right) & (vcount >= slug_y) & (vcount < slug_bottom);

    // 20, 192
    wire energy_zero = (energy == 8'd0);

    wire [9:0] energy_bar_left = 10'd16;
    wire [9:0] energy_bar_right = 10'd36; 
    wire [9:0] energy_bar_bottom = 10'd336;

    wire n192 = (energy >= 8'd192);
    wire [7:0] e_sat_hi = {8{n192}} & 8'd192;
    wire [7:0] e_sat_lo = {8{~n192}} & energy;
    wire [7:0] e_sat8 = e_sat_hi | e_sat_lo; 
    wire [9:0] energy_h_sat = {2'b00, e_sat8};


    wire special_zero = zero_and_btnu;
    wire show_bar = ~slug_dead & ~special_zero & ~zero_and_btnu;

    // when show_bar == 0 : energy_h_live becomes 0 st bar is fully invisible
    wire [9:0] bar_mask = {10{show_bar}};
    wire [9:0] energy_h_live = energy_h_sat & bar_mask;
    wire [9:0] energy_bar_top = energy_bar_bottom - energy_h_live;

    wire in_energy_bar = (hcount >= energy_bar_left) & (hcount < energy_bar_right) & (vcount >= energy_bar_top) & (vcount < energy_bar_bottom);

    wire in_trains = in_train_left | in_train_mid | in_train_right;


    wire normal_play = ~slug_dead & ~special_zero;

    wire slug_purple = normal_play & slug_hovering & ~energy_zero & hover_flash & in_slug;


    wire slug_yellow_normal = normal_play & (~slug_hovering | energy_zero) & in_slug;

    wire slug_yellow_special = special_zero & in_slug;


    wire slug_yellow_gameover = slug_dead & gameover_flash & in_slug;

    wire slug_yellow = slug_yellow_normal | slug_yellow_special | slug_yellow_gameover;
    
    wire [3:0] red_pix = in_border ? 4'hF : slug_yellow ? 4'hF : slug_purple ? 4'hF : 4'h0;

    wire [3:0] green_pix = in_border ? 4'hF : slug_yellow ? 4'hF : in_energy_bar ? 4'hF : 4'h0;
    
    wire [3:0] blue_pix = in_border ? 4'hF : slug_purple ? 4'hF :(~slug_yellow & in_trains) ? 4'hF : 4'h0;
     
    assign vgaRed = active_region ? red_pix : 4'h0;
    
    assign vgaGreen = active_region ? green_pix : 4'h0;
    
    assign vgaBlue = active_region ? blue_pix : 4'h0;
    
endmodule


