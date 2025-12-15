`timescale 1ns / 1ps
module lab6_top(
    input clkin,
    input btnC,
    input btnU,
    input btnL,
    input btnR,
    input btnD,
    input [3:0] sw,
    output [3:0] vgaRed,
    output [3:0] vgaGreen,
    output [3:0] vgaBlue,
    output Hsync,
    output Vsync,
    output [6:0] seg,
    output [3:0] an
);
    wire clk;
    wire [1:0] digsel;
    labVGA_clks clk_generate(.clkin(clkin), .greset(btnD), .clk(clk), .digsel(digsel));

    wire [9:0] hcount;
    wire [9:0] vcount;
    wire frame_pulse;
    vga_pixel_address pixel_loc(.clk(clk), .reset(btnD), .hcount(hcount), .vcount(vcount), .frame_pulse(frame_pulse));

    wire active_region;
    vga_sync_gen sync(.hcount(hcount), .vcount(vcount), .Hsync(Hsync), .Vsync(Vsync), .active_region(active_region));

    wire [7:0] energy;
    wire dead;
    
    wire slug_hovering; 
    
    wire [9:0] slug_x;

    wire in_train_L;
    wire in_train_M;
    wire in_train_R;
    
    wire score_L;
    wire score_M;
    wire score_R;
    
    wire collide_L;
    wire collide_M;
    wire collide_R;
    
    wire collide_any = collide_L | collide_M | collide_R;

    wire cheat_mode = sw[3];  

    wire hover_protect = slug_hovering & (|energy); 
    
    wire armed_collision = collide_any & ~hover_protect & ~cheat_mode;  

    wire game_over_q;
    wire game_over_d = game_over_q | armed_collision;
    FDRE #(.INIT(1'b0)) GOFF (.C(clk), .R(btnD), .CE(1'b1), .D(game_over_d), .Q(game_over_q));

    wire run_en  = ~game_over_q;
    wire frame_pulse_g = frame_pulse & run_en;
    

    // TEST THIS
    energy_controller contorl(  .clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g),  .hovering(slug_hovering), .game_started(run_en), .btnU_lock(btnU), .energy(energy), .dead_zero(dead)  );

    slug_position slugc( .clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g), .btnL(btnL), .btnR(btnR), .btnU(btnU), .btnC(btnC), .energy(energy), .slug_x(slug_x), .slug_hovering(slug_hovering));

    wire blink;
    blink_divider6 BLINK (.clk(clk), .reset(btnD), .frame_pulse(frame_pulse), .bit5(blink));

    wire energy_zero_q;
    FDRE #(.INIT(1'b0)) e ( .C(clk), .R(btnD), .CE (1'b1), .D(dead), .Q(energy_zero_q));

    // only flash while hovering AND energy > 0
    wire can_hover = slug_hovering & ~energy_zero_q;
    wire hover_flash = can_hover & blink;

    wire zero_and_btnu = energy_zero_q & btnU;

    wire gameover_flash = game_over_q & blink;


    wire [9:0] left_xL = 10'd330, left_xR = 10'd390;
    
    wire [9:0] mid_xL = 10'd400, mid_xR = 10'd460;
    
    wire [9:0] right_xL = 10'd470, right_xR = 10'd530;

    wire open_L_base;
    wire open_R_base; 
    wire open_M_base;
    
    track_open_schedule opener(.clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g), .start_btnC(btnC), .left_open(open_L_base), .right_open(open_R_base), .mid_open(open_M_base)  );


    wire [15:0] seed_q;
    
    wire up = frame_pulse_g; 
    wire dw = 1'b0;
    
    wire ld = btnD;
    wire [15:0] Din = 16'd0;
    
    countUD16L phase_counter ( .clk_i(clk), .up_i(up), .dw_i(dw), .ld_i(ld),.Din_i(Din), .Q_o(seed_q), .utc_o(), .dtc_o() );
    
    wire [7:0] seed8 = seed_q[7:0];
    
    wire open_L1 = open_L_base;
    wire open_L2 = open_L_base & (seed8 >= 8'd16);
    
    wire open_R1 = open_R_base;
    wire open_R2 = open_R_base & (seed8 >= 8'd28);
    
    wire open_M1 = open_M_base;
    wire open_M2 = open_M_base & (seed8 >= 8'd40);


    wire in_L1;
    wire in_L2;
    
    wire in_M1;
    wire in_M2;
    
    wire in_R1;
    wire in_R2;
    
    wire sc_L1;
    wire sc_L2;
    
    wire sc_M1;
    wire sc_M2;
    
    wire sc_R1;
    wire sc_R2;
    wire col_L1;
    wire col_L2;
    
    wire col_M1;
    wire col_M2;
    wire col_R1;
    wire col_R2;

    train_track LEFT1 (.clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g),.open_track(open_L1), .mid_track(1'b0), .hcount(hcount), .vcount(vcount),
    .x_left(left_xL), .x_right(left_xR), .slug_x(slug_x), .in_train(in_L1), .score_pulse(sc_L1), .collide(col_L1));

    train_track LEFT2 (.clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g), .open_track(open_L2), .mid_track(1'b0), .hcount(hcount), .vcount(vcount),
    .x_left(left_xL), .x_right(left_xR), .slug_x(slug_x), .in_train(in_L2), .score_pulse(sc_L2), .collide(col_L2));

    train_track MID1 (.clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g), .open_track(open_M1), .mid_track(1'b1), .hcount(hcount), .vcount(vcount),
    .x_left(mid_xL), .x_right(mid_xR), .slug_x(slug_x), .in_train(in_M1), .score_pulse(sc_M1), .collide(col_M1));

    train_track MID2 (.clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g), .open_track(open_M2), .mid_track(1'b1), .hcount(hcount), .vcount(vcount),
    .x_left(mid_xL), .x_right(mid_xR), .slug_x(slug_x), .in_train(in_M2), .score_pulse(sc_M2), .collide(col_M2));

    train_track RIGHT1(.clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g),.open_track(open_R1), .mid_track(1'b0), .hcount(hcount), .vcount(vcount),
    .x_left(right_xL), .x_right(right_xR), .slug_x(slug_x), .in_train(in_R1), .score_pulse(sc_R1), .collide(col_R1));

    train_track RIGHT2(.clk(clk), .reset(btnD), .frame_pulse(frame_pulse_g), .open_track(open_R2), .mid_track(1'b0), .hcount(hcount), .vcount(vcount),
    .x_left(right_xL), .x_right(right_xR), .slug_x(slug_x), .in_train(in_R2), .score_pulse(sc_R2), .collide(col_R2));

    assign in_train_L = in_L1 | in_L2;
    assign in_train_M = in_M1 | in_M2;
    assign in_train_R = in_R1 | in_R2;
    
    assign score_L = sc_L1 | sc_L2;
    assign score_M = sc_M1 | sc_M2;
    assign score_R = sc_R1 | sc_R2;
    
    assign collide_L = col_L1 | col_L2;
    assign collide_M = col_M1 | col_M2;
    assign collide_R = col_R1 | col_R2;

    vga_color_gen color_gen(.hcount(hcount), .vcount(vcount), .active_region(active_region), .slug_x(slug_x), .slug_hovering(can_hover),
    .hover_flash(hover_flash), .gameover_flash(gameover_flash),.energy(energy), .in_train_left(in_train_L), .in_train_mid(in_train_M), .in_train_right(in_train_R),
    .collide_any(collide_any), .slug_dead(game_over_d), .zero_and_btnu (zero_and_btnu), .vgaRed(vgaRed), .vgaGreen(vgaGreen), .vgaBlue(vgaBlue));
    
    wire score_any = score_L | score_M |score_R;
    wire safe_point = score_any & ~collide_any & run_en;
    

    wire [3:0] ones_q;
    wire tens_q;
    
    score_counter SCORE(.clk(clk), .reset(btnD), .inc_pulse(safe_point), .ones_q(ones_q), .tens_q(tens_q));
    
    tenOne muxer(.clk(clk), .reset(btnD), .ones(ones_q), .tens(tens_q), .seg(seg), .an(an));
endmodule
