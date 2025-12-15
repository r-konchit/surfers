module vga_sync_gen(
    input [9:0] hcount,
    input [9:0] vcount,
    output Hsync,
    output Vsync,
    output active_region
);
    // low from 656 to 751 => 96 
    assign Hsync = ~((hcount >= 10'd656) & (hcount < 10'd752));
    
    // low for 490 and 491
    assign Vsync = ~((vcount == 10'd490) | (vcount == 10'd491));
    
    // first 640 480 
    assign active_region = (hcount < 10'd640) & (vcount < 10'd480);
    
endmodule