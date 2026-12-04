`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 07:55:49 PM
// Design Name: 
// Module Name: alutb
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


module alutb(
    );
    
    logic [7:0] display_data;
    logic [7:0] processed_data;
    
    alu dut (.display_data(display_data), .processed_data(processed_data)); 
    
    initial begin
        display_data = 8'b00000000;
        #200
        display_data = 8'b11101111;
        #200
        display_data = 8'b00010100;
        #200
        display_data = 8'b01111101;
        #200
    end
    
endmodule
