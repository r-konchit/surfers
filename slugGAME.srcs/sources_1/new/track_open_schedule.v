`timescale 1ns / 1ps
module track_open_schedule(
    input clk,
    input reset,
    input frame_pulse,
    input start_btnC,
    output left_open,
    output right_open,
    output mid_open
);

    // need to make it control when each train is active 

    wire game_q;
    wire game_d = game_q | start_btnC;

    FDRE #(.INIT(1'b0)) GAME (  .C(clk), .R(reset), .CE(1'b1), .D(game_d),  .Q(game_q));

    
    // only goes up when:
    //  frame_pulse = 1
    //  game_q = 1

    wire up_en = frame_pulse & game_q;
    wire dw_en = 1'b0; // doesnt count down
    
    // loads a zero
    wire ld_en = reset; 
    wire [15:0] count_din = 16'd0;
    wire [15:0] frame_count;

    countUD16L FRAME_COUNTER ( .clk_i(clk), .up_i(up_en), .dw_i(dw_en), .ld_i(ld_en), .Din_i(count_din), .Q_o(frame_count),  .utc_o(), .dtc_o());
    
    
    wire right_en = (frame_count >= 16'd120);
    wire mid_en = (frame_count >= 16'd480);

    assign left_open = game_q;
    assign right_open = game_q & right_en;
    assign mid_open = game_q & mid_en;

endmodule
