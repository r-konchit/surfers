`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2025 01:29:02 AM
// Design Name: 
// Module Name: train_track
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
//////////////////////////////////////////////////////////////////////////////////

module train_track(
    input clk,
    input reset,
    input frame_pulse,    
    input open_track,   
    input mid_track,    
    input [9:0] hcount,
    input [9:0] vcount,
    input [9:0] x_left,
    input [9:0] x_right,
    input [9:0] slug_x, 
    output in_train, 
    output score_pulse,  
    output collide   
);


    // basically each train has a: wait count, wait flag, and a next state 
    
    

    wire [9:0] start_threshold = mid_track ? 10'd440 : 10'd400; 
    
    
    wire [9:0] score_row       = 10'd376;                     
    wire [6:0] base_len        = 7'd60;

    // do the random number shit:
    wire [7:0] rnd_q;
    lfsr RANDOO(.clk_i(clk), .q_o(rnd_q));
    wire [6:0] rnd_wait = rnd_q[6:0];                
    wire [5:0] rnd_lenB = rnd_q[5:0];                  
    wire [6:0] rnd_len  = base_len + {1'b0, rnd_lenB};


    // for train A:
    wire [8:0] A_y_q;
    wire [8:0] A_y_d; 
    
    wire [6:0] A_len_q;
    wire [6:0] A_len_d;
    
    wire [6:0] A_wait_q;
    wire [6:0] A_wait_d;
    
    wire A_active_q;
    wire A_active_d;
    
    wire A_waiting_q;
    wire A_waiting_d;
    
    wire A_arm_q;
    wire A_arm_d;
    
    wire [8:0] B_y_q;
    wire [8:0] B_y_d; 
    
    wire [6:0] B_len_q;
    wire [6:0] B_len_d;
    
    wire [6:0] B_wait_q;
    wire [6:0] B_wait_d;
    
    wire B_active_q;
    wire B_active_d;
    
    wire B_waiting_q;
    wire B_waiting_d;
    
    wire B_arm_q;
    wire B_arm_d;


    wire [9:0] A_top10 = {1'b0, A_y_q};
    wire [9:0] B_top10 = {1'b0, B_y_q};
    
    wire [9:0] A_bottom10 = A_top10 + {3'b000, A_len_q};
    wire [9:0] B_bottom10 = B_top10 + {3'b000, B_len_q};



    wire A_can_start = ~A_active_q & ~A_waiting_q;
    
    wire B_can_start = ~B_active_q & ~B_waiting_q;

    wire start_A = (open_track & A_can_start) | (A_arm_q & A_can_start);
    
    wire start_B = (B_arm_q & B_can_start);

    wire set_A_arm = frame_pulse & (B_bottom10 == start_threshold);
    wire set_B_arm = frame_pulse & (A_bottom10 == start_threshold);

    assign A_arm_d = (A_arm_q | set_A_arm) & ~start_A;
    assign B_arm_d = (B_arm_q | set_B_arm) & ~start_B;

   
   
   // non zero here (works)
    wire A_wait_nz = | A_wait_q;
    wire B_wait_nz = | B_wait_q;
    
    
    
    assign A_waiting_d = start_A ? 1'b1 : (A_waiting_q & A_wait_nz);
    assign B_waiting_d = start_B ? 1'b1 : (B_waiting_q & B_wait_nz);
    
    

    wire [6:0] A_wait_dec = A_wait_q - 7'd1;
    wire [6:0] B_wait_dec = B_wait_q - 7'd1;
    
    // if they ==1: load a random wait time
    // hits a new frame when wating

    assign A_wait_d = start_A ? rnd_wait : (A_waiting_q & A_wait_nz & frame_pulse) ? A_wait_dec : A_wait_q;

    assign B_wait_d = start_B ? rnd_wait : (B_waiting_q & B_wait_nz & frame_pulse) ? B_wait_dec : B_wait_q;

    wire A_wait_done_now = A_waiting_q & ~A_wait_nz;
    wire B_wait_done_now = B_waiting_q & ~B_wait_nz;

    // !!!!!! keep active until TOP reaches bottom edge !!!!!!!!!!!!!
    wire A_off = (A_top10 >= 10'd480);
    wire B_off = (B_top10 >= 10'd480);

    assign A_active_d = (A_active_q & ~A_off) |(~A_active_q & (A_wait_done_now | (start_A & (rnd_wait == 7'd0))));
    assign B_active_d = (B_active_q & ~B_off) |(~B_active_q & (B_wait_done_now | (start_B & (rnd_wait == 7'd0))));

    // restart
    assign A_len_d = start_A ? rnd_len : A_len_q;
    assign B_len_d = start_B ? rnd_len : B_len_q;

    // move a pixel OR load TOP=0 when becoming active
    wire [8:0] A_y_plus1 = A_y_q + (frame_pulse ? 9'd1 : 9'd0);
    wire [8:0] B_y_plus1 = B_y_q + (frame_pulse ? 9'd1 : 9'd0);

    assign A_y_d = (A_wait_done_now | (start_A & (rnd_wait == 7'd0))) ? 9'd0 : (A_active_q & ~A_off) ? A_y_plus1 : A_y_q;

    assign B_y_d = (B_wait_done_now | (start_B & (rnd_wait == 7'd0))) ? 9'd0 : (B_active_q & ~B_off) ? B_y_plus1 : B_y_q;

    wire scoreA = frame_pulse & A_active_q & (A_top10 == score_row);
    wire scoreB = frame_pulse & B_active_q & (B_top10 == score_row);
    assign score_pulse = scoreA | scoreB;

    wire in_x = (hcount >= x_left) & (hcount < x_right);


    // slsowly appears ontop this WORKS DONT TOUCH
    wire [9:0] A_draw_top = A_top10[9] ? 10'd0 : A_top10;  //  negative to 0
    wire [9:0] B_draw_top = B_top10[9] ? 10'd0 : B_top10;
    
    // leave from bottom 
    wire [9:0] A_draw_bot = (A_bottom10 < 10'd480) ? A_bottom10 : 10'd480;
    wire [9:0] B_draw_bot = (B_bottom10 < 10'd480) ? B_bottom10 : 10'd480;
    
    // final
    wire in_A = A_active_q & in_x & (vcount >= A_draw_top) & (vcount < A_draw_bot);
    wire in_B = B_active_q & in_x & (vcount >= B_draw_top) & (vcount < B_draw_bot);
    assign in_train = in_A | in_B;


  // COLLISION
    wire [9:0] slug_left = slug_x;
    wire [9:0] slug_right = slug_x + 10'd16;
    wire [9:0] slug_top = 10'd360;
    wire [9:0] slug_bot = 10'd376;

    wire x_ov = (slug_right > x_left) & (slug_left < x_right);
    
    wire A_y_ov = (A_top10 < slug_bot) & (A_bottom10 > slug_top);
    wire B_y_ov = (B_top10 < slug_bot) & (B_bottom10 > slug_top);

    wire A_hit = A_active_q & x_ov & A_y_ov;
    wire B_hit = B_active_q & x_ov & B_y_ov;
    assign collide = A_hit | B_hit;

    // USE 2 TRAINS!!!
    
    // A IS FIRST AND YOU HAVE TO WAIT FOR IT TO GO DOWN BEFORE SENDING IN ANOTHER TRAIN
    FDRE #(.INIT(1'b0)) Aactive (.C(clk), .R(reset), .CE(1'b1), .D(A_active_d),  .Q(A_active_q));
    FDRE #(.INIT(1'b0)) Await (.C(clk), .R(reset), .CE(1'b1), .D(A_waiting_d), .Q(A_waiting_q));
    FDRE #(.INIT(1'b0)) Astart  (.C(clk), .R(reset), .CE(1'b1), .D(A_arm_d),     .Q(A_arm_q));
    
    // vertical pos:
    FDRE #(.INIT(1'b0)) y0 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[0]), .Q(A_y_q[0]));
    FDRE #(.INIT(1'b0)) y1 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[1]), .Q(A_y_q[1]));
    FDRE #(.INIT(1'b0)) y2 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[2]), .Q(A_y_q[2]));
    FDRE #(.INIT(1'b0)) y3 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[3]), .Q(A_y_q[3]));
    FDRE #(.INIT(1'b0)) y4 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[4]), .Q(A_y_q[4]));
    FDRE #(.INIT(1'b0)) y5 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[5]), .Q(A_y_q[5]));
    FDRE #(.INIT(1'b0)) y6 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[6]), .Q(A_y_q[6]));
    FDRE #(.INIT(1'b0)) y7 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[7]), .Q(A_y_q[7]));
    FDRE #(.INIT(1'b0)) y8 (.C(clk), .R(reset), .CE(1'b1), .D(A_y_d[8]), .Q(A_y_q[8]));
    
    // train height:
    FDRE #(.INIT(1'b0)) Al0 (.C(clk), .R(reset), .CE(1'b1), .D(A_len_d[0]), .Q(A_len_q[0]));
    FDRE #(.INIT(1'b0)) Al1 (.C(clk), .R(reset), .CE(1'b1), .D(A_len_d[1]), .Q(A_len_q[1]));
    FDRE #(.INIT(1'b0)) Al2 (.C(clk), .R(reset), .CE(1'b1), .D(A_len_d[2]), .Q(A_len_q[2]));
    FDRE #(.INIT(1'b0)) Al3 (.C(clk), .R(reset), .CE(1'b1), .D(A_len_d[3]), .Q(A_len_q[3]));
    FDRE #(.INIT(1'b0)) Al4 (.C(clk), .R(reset), .CE(1'b1), .D(A_len_d[4]), .Q(A_len_q[4]));
    FDRE #(.INIT(1'b0)) Al5 (.C(clk), .R(reset), .CE(1'b1), .D(A_len_d[5]), .Q(A_len_q[5]));
    FDRE #(.INIT(1'b0)) Al6 (.C(clk), .R(reset), .CE(1'b1), .D(A_len_d[6]), .Q(A_len_q[6]));
    
    // WAIT timer
    FDRE #(.INIT(1'b0)) Aw0 (.C(clk), .R(reset), .CE(1'b1), .D(A_wait_d[0]), .Q(A_wait_q[0]));
    FDRE #(.INIT(1'b0)) Aw1 (.C(clk), .R(reset), .CE(1'b1), .D(A_wait_d[1]), .Q(A_wait_q[1]));
    FDRE #(.INIT(1'b0)) Aw2 (.C(clk), .R(reset), .CE(1'b1), .D(A_wait_d[2]), .Q(A_wait_q[2]));
    FDRE #(.INIT(1'b0)) Aw3 (.C(clk), .R(reset), .CE(1'b1), .D(A_wait_d[3]), .Q(A_wait_q[3]));
    FDRE #(.INIT(1'b0)) Aw4 (.C(clk), .R(reset), .CE(1'b1), .D(A_wait_d[4]), .Q(A_wait_q[4]));
    FDRE #(.INIT(1'b0)) Aw5 (.C(clk), .R(reset), .CE(1'b1), .D(A_wait_d[5]), .Q(A_wait_q[5]));
    FDRE #(.INIT(1'b0)) Aw6 (.C(clk), .R(reset), .CE(1'b1), .D(A_wait_d[6]), .Q(A_wait_q[6]));

    FDRE #(.INIT(1'b0)) Bactive (.C(clk), .R(reset), .CE(1'b1), .D(B_active_d),  .Q(B_active_q));
    FDRE #(.INIT(1'b0)) Bwait (.C(clk), .R(reset), .CE(1'b1), .D(B_waiting_d), .Q(B_waiting_q));
    FDRE #(.INIT(1'b0)) Bstart (.C(clk), .R(reset), .CE(1'b1), .D(B_arm_d),     .Q(B_arm_q));

    FDRE #(.INIT(1'b0)) By0 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[0]), .Q(B_y_q[0]));
    FDRE #(.INIT(1'b0)) By1 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[1]), .Q(B_y_q[1]));
    FDRE #(.INIT(1'b0)) By2 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[2]), .Q(B_y_q[2]));
    FDRE #(.INIT(1'b0)) By3 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[3]), .Q(B_y_q[3]));
    FDRE #(.INIT(1'b0)) By4 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[4]), .Q(B_y_q[4]));
    FDRE #(.INIT(1'b0)) By5 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[5]), .Q(B_y_q[5]));
    FDRE #(.INIT(1'b0)) By6 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[6]), .Q(B_y_q[6]));
    FDRE #(.INIT(1'b0)) By7 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[7]), .Q(B_y_q[7]));
    FDRE #(.INIT(1'b0)) By8 (.C(clk), .R(reset), .CE(1'b1), .D(B_y_d[8]), .Q(B_y_q[8]));

    FDRE #(.INIT(1'b0)) Bl0 (.C(clk), .R(reset), .CE(1'b1), .D(B_len_d[0]), .Q(B_len_q[0]));
    FDRE #(.INIT(1'b0)) Bl1 (.C(clk), .R(reset), .CE(1'b1), .D(B_len_d[1]), .Q(B_len_q[1]));
    FDRE #(.INIT(1'b0)) Bl2 (.C(clk), .R(reset), .CE(1'b1), .D(B_len_d[2]), .Q(B_len_q[2]));
    FDRE #(.INIT(1'b0)) Bl3 (.C(clk), .R(reset), .CE(1'b1), .D(B_len_d[3]), .Q(B_len_q[3]));
    FDRE #(.INIT(1'b0)) Bl4 (.C(clk), .R(reset), .CE(1'b1), .D(B_len_d[4]), .Q(B_len_q[4]));
    FDRE #(.INIT(1'b0)) Bl5 (.C(clk), .R(reset), .CE(1'b1), .D(B_len_d[5]), .Q(B_len_q[5]));
    FDRE #(.INIT(1'b0)) Bl6 (.C(clk), .R(reset), .CE(1'b1), .D(B_len_d[6]), .Q(B_len_q[6]));
    
    
    FDRE #(.INIT(1'b0)) Bw0 (.C(clk), .R(reset), .CE(1'b1), .D(B_wait_d[0]), .Q(B_wait_q[0]));
    FDRE #(.INIT(1'b0)) Bw1 (.C(clk), .R(reset), .CE(1'b1), .D(B_wait_d[1]), .Q(B_wait_q[1]));
    FDRE #(.INIT(1'b0)) Bw2 (.C(clk), .R(reset), .CE(1'b1), .D(B_wait_d[2]), .Q(B_wait_q[2]));
    FDRE #(.INIT(1'b0)) Bw3 (.C(clk), .R(reset), .CE(1'b1), .D(B_wait_d[3]), .Q(B_wait_q[3]));
    FDRE #(.INIT(1'b0)) Bw4 (.C(clk), .R(reset), .CE(1'b1), .D(B_wait_d[4]), .Q(B_wait_q[4]));
    FDRE #(.INIT(1'b0)) Bw5 (.C(clk), .R(reset), .CE(1'b1), .D(B_wait_d[5]), .Q(B_wait_q[5]));
    FDRE #(.INIT(1'b0)) Bw6 (.C(clk), .R(reset), .CE(1'b1), .D(B_wait_d[6]), .Q(B_wait_q[6]));
endmodule
