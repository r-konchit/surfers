module vga_pixel_address(
    input clk,
    input reset,
    output [9:0] hcount,
    output [9:0] vcount,
    output frame_pulse
);
    wire hcount_max, vcount_max;
    wire [15:0] hcount_full, vcount_full;
    
    // horizontal counter,  0-799
    countUD16L hcounter( .clk_i(clk), .up_i(~reset), .dw_i(1'b0), .ld_i(hcount_max), .Din_i(16'd0), .Q_o(hcount_full), .utc_o(),.dtc_o()  );
    
    assign hcount = hcount_full[9:0];
    assign hcount_max = (hcount == 10'd799);
    
    // verticel counter   0-524 
    countUD16L vcounter(.clk_i(clk), .up_i(hcount_max & ~reset), .dw_i(1'b0), .ld_i(vcount_max & hcount_max), .Din_i(16'd0),.Q_o(vcount_full), .utc_o(), .dtc_o()  );
    
    assign vcount = vcount_full[9:0];
    assign vcount_max = (vcount == 10'd524);
    
    // high for one clock outside 
    assign frame_pulse = (hcount == 10'd0) & (vcount == 10'd480);
    
endmodule