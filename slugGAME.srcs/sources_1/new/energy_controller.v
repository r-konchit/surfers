`timescale 1ns / 1ps

module energy_controller(
    input clk,
    input reset,       
    input frame_pulse,
    input hovering,
    input game_started,
    input btnU_lock,
    output [7:0] energy, 
    output dead_zero
    
);


    wire run = frame_pulse & game_started;

    wire [7:0] energy_q;


    wire [7:0] full_energy = 8'd192;

    wire at_zero = ~(|energy_q); 
    
    wire at_full = (energy_q == full_energy);
    
    // TEST THIS
    wire lock_zero = at_zero & btnU_lock;


    // mutually exclusive
    wire dec_en = run & hovering & ~at_zero;
    
//    wire inc_en = run & ~hovering & ~at_full;

    wire inc_en = run & ~hovering & ~at_full & ~lock_zero;


    // subtract if dec_en, else 
    wire [7:0] e_after_dec = energy_q - {7'b0000000, dec_en};
    wire [7:0] e_after_inc = e_after_dec + {7'b0000000, inc_en};

    wire [7:0] rst_mask = {8{reset}};
    wire [7:0] norst_mask = {8{~reset}};

    wire [7:0] e_next = (rst_mask & full_energy) | (norst_mask & e_after_inc);

    // holds the energy val
    FDRE #(.INIT(1'b0)) e0 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[0]), .Q(energy_q[0]));
    FDRE #(.INIT(1'b0)) e1 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[1]), .Q(energy_q[1]));
    FDRE #(.INIT(1'b0)) e2 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[2]), .Q(energy_q[2]));
    FDRE #(.INIT(1'b0)) e3 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[3]), .Q(energy_q[3]));
    FDRE #(.INIT(1'b0)) e4 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[4]), .Q(energy_q[4]));
    FDRE #(.INIT(1'b0)) e5 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[5]), .Q(energy_q[5]));
    
    // 192 = 11000000
    FDRE #(.INIT(1'b1)) e6 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[6]), .Q(energy_q[6])); 
    FDRE #(.INIT(1'b1)) e7 (.C(clk), .R(1'b0), .CE(1'b1), .D(e_next[7]), .Q(energy_q[7]));

    assign energy = energy_q;
    assign dead_zero = at_zero;

endmodule
