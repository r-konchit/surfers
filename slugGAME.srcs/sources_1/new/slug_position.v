`timescale 1ns / 1ps
module slug_position(
    input clk,
    input reset,
    input frame_pulse,
    input btnL,
    input btnR,
    input btnU,
    input btnC,
    input [7:0] energy,
    output [9:0] slug_x,
    output slug_hovering
);
    // center - 8
    wire [9:0] C0 = 10'd360, C1 = 10'd430, C2 = 10'd500;
    wire [9:0] X0 = 10'd352, X1 = 10'd422, X2 = 10'd492;

    // states
    wire [9:0] slug_x_q;
    wire [1:0] target_track_q;  
    wire [1:0] current_track_q;
    
    wire transitioning_q;
    wire hovering_q;
    wire game_started_q;
    wire btnL_prev_q;
    wire btnR_prev_q;

    // q next
    wire [9:0] slug_x_d;
    wire [1:0] target_track_d;
    wire [1:0] current_track_d;
    wire transitioning_d;
    wire hovering_d;
    wire game_started_d;
    wire btnL_prev_d, btnR_prev_d;

   
    wire btnL_edge = btnL & ~btnL_prev_q & frame_pulse;
    wire btnR_edge = btnR & ~btnR_prev_q & frame_pulse;
    
    assign btnL_prev_d = frame_pulse ? btnL : btnL_prev_q;
    assign btnR_prev_d = frame_pulse ? btnR : btnR_prev_q;

    // start with btnC
    assign game_started_d = game_started_q | btnC;

    // target X from target track
    wire [9:0] target_x = (target_track_q==2'd0) ? X0 : (target_track_q==2'd1) ? X1 : X2;

    // works: movement conditions 
    wire at_target = (slug_x_q == target_x);
    wire can_move_left = ~transitioning_q & ~hovering_q & (current_track_q != 2'd0);
    wire can_move_right = ~transitioning_q & ~hovering_q & (current_track_q != 2'd2);


    wire [1:0] target_minus_1 = current_track_q - 2'd1;
    wire [1:0] target_plus_1 = current_track_q + 2'd1;

    assign target_track_d = (btnL_edge & can_move_left  & game_started_q) ? target_minus_1:
    (btnR_edge & can_move_right & game_started_q) ? target_plus_1  : target_track_q;

    // transition while NOT at target
    assign transitioning_d = game_started_q & ~at_target;

    assign current_track_d = at_target ? target_track_q : current_track_q;

    // TODO HOVER TO FIX!!!!
    wire can_hover = (current_track_q==2'd1) & at_target & (energy!=8'd0) & game_started_q;
    assign hovering_d = can_hover & btnU;

    wire [9:0] x_plus2 = slug_x_q + 10'd2;
    wire [9:0] x_minus2 = slug_x_q - 10'd2;
    wire moving_right = transitioning_q & (slug_x_q < target_x);
    wire moving_left = transitioning_q & (slug_x_q > target_x);

    assign slug_x_d = (~game_started_q) ? X1 : (~frame_pulse)? slug_x_q : moving_right ? x_plus2  : moving_left ? x_minus2 : slug_x_q;

    FDRE #(.INIT(1'b0)) start(.C(clk), .R(reset), .CE(1'b1), .D(game_started_d), .Q(game_started_q));
    FDRE #(.INIT(1'b0)) hover (.C(clk), .R(reset), .CE(1'b1), .D(hovering_d),     .Q(hovering_q));
    FDRE #(.INIT(1'b0)) transition (.C(clk),. R(reset), .CE(1'b1), .D(transitioning_d),.Q(transitioning_q));
    FDRE #(.INIT(1'b0)) btnL_prev (.C(clk), .R(reset), .CE(1'b1), .D(btnL_prev_d), .Q(btnL_prev_q));
    FDRE #(.INIT(1'b0)) btnR_prev (.C(clk), .R(reset), .CE(1'b1), .D(btnR_prev_d), .Q(btnR_prev_q));

    // current track in middle
    FDRE #(.INIT(1'b1)) target_track_ff0 (.C(clk), .R(reset), .CE(1'b1), .D(target_track_d[0]), .Q(target_track_q[0]));
    FDRE #(.INIT(1'b0)) target_track_ff1 (.C(clk), .R(reset), .CE(1'b1), .D(target_track_d[1]), .Q(target_track_q[1]));

    FDRE #(.INIT(1'b1)) current_track_ff0 (.C(clk), .R(reset), .CE(1'b1), .D(current_track_d[0]), .Q(current_track_q[0]));
    FDRE #(.INIT(1'b0)) current_track_ff1 (.C(clk), .R(reset), .CE(1'b1), .D(current_track_d[1]), .Q(current_track_q[1]));

    // 422 = 10'b01101001_10
    // hold onto its loc
    FDRE #(.INIT(1'b0)) loc0 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[0]), .Q(slug_x_q[0]));
    FDRE #(.INIT(1'b1)) loc1 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[1]), .Q(slug_x_q[1]));
    FDRE #(.INIT(1'b1)) loc2 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[2]), .Q(slug_x_q[2]));
    FDRE #(.INIT(1'b0)) loc3 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[3]), .Q(slug_x_q[3]));
    FDRE #(.INIT(1'b0)) loc4 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[4]), .Q(slug_x_q[4]));
    FDRE #(.INIT(1'b1)) loc5 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[5]), .Q(slug_x_q[5]));
    FDRE #(.INIT(1'b0)) loc6 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[6]), .Q(slug_x_q[6]));
    FDRE #(.INIT(1'b1)) loc7 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[7]), .Q(slug_x_q[7]));
    FDRE #(.INIT(1'b0)) loc8 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[8]), .Q(slug_x_q[8]));
    FDRE #(.INIT(1'b1)) loc9 (.C(clk), .R(reset), .CE(1'b1), .D(slug_x_d[9]), .Q(slug_x_q[9]));

    assign slug_x = slug_x_q;
    assign slug_hovering = hovering_q;
endmodule
