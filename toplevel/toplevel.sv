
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
        input logic clk,
        input logic vauxp0,               // Analog positive: Pmod JA pin 1 (B13)
        input logic vauxn0,                // Analog negative: Pmod JA pin 2 (A13)
        
        output logic [ADDR_BITS-1:0] read_addr, // Sized for memory
        input logic [PIXEL_BITS-1:0] read_data, // Sized for memory
        output logic [7:0] red, // red pixel information
        output logic [7:0] green, // green pixel information
        output logic [7:0] blue, // blue pixel information
        output logic hsync, // HSYNC to HDMI
        output logic vsync, // VSYNC for HDMI
        output logic de // Data enable - During VSYNC
    );
    
    
endmodule
