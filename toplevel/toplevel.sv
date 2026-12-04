`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/04/2026 07:40:06 PM
// Design Name: 
// Module Name: toplevel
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


module toplevel
        import HDMI_info::*; // Header include
(
        //for the xadc_capture
        input logic clk,
        input logic vauxp0,               // Analog positive: Pmod JA pin 1 (B13)
        input logic vauxn0,                // Analog negative: Pmod JA pin 2 (A13)
        
        //for the controller
        input logic csync, //for the controler hsync
        input logic cvsync,
        input logic oddeven,
        
        output logic [ADDR_BITS-1:0] read_addr, // Sized for memory
        output logic [7:0] red, // red pixel information
        output logic [7:0] green, // green pixel information
        output logic [7:0] blue, // blue pixel information
        output logic hsync, // HSYNC to HDMI
        output logic vsync, // VSYNC for HDMI
        output logic de // Data enable - During VSYNC
    );
    
        logic [11:0] sample;
        logic sample_valid, wea;
        logic [7:0] display_data;
        logic pixel_clk;
        
    
        xadc_capture block1 (.clk(clk), .vauxp0(vauxp0), .vauxn0(vauxn0), .sample(sample), .sample_valid(sample_valid));
        
        controller block2 (.clk(clk), .csync(csync), .cvsync(cvsync), .oddeven(oddeven), .wea(wea));
        
        memory block3 (.clk(clk), .sample(sample), .sample_valid(sample_valid), .wea(wea), .display_data(display_data));
        
        HDMIout block4 (.pixel_clk(pixel_clk), .read_addr(read_addr), .read_data(display_data), .red(red), 
            .green(green), .blue(blue), .hsync(hsync), .vsync(vsync), .de(de));
endmodule
