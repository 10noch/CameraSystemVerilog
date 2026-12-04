`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 07:33:58 PM
// Design Name: 
// Module Name: alu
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


module alu
    import HDMI_info::*; // Header include
    (
    input logic [7:0] display_data,
    output logic [7:0] processed_data
    );
    
    //I am making code so if the brightness is below a certain point, then it shoots up to being white. then if it above a certain point, then it goes to black. If it is in the middle, it is straight grey
    // so it should invert the things.
    // this isn't a kernel this is just affecting each pixel by itself

    // 8 bits is 255 values
    // each section is 85 numbers
    // if it is below 85, go to white
    // if it is between 85 and 175, go to grey
    // if it is greater than 175, go to black
    
 always_comb begin
    if (display_data <= 8'b01010101) processed_data = 8'b11111111; //if it is below 85 then the output is white
    else if (display_data <= 8'b10101111 && display_data > 8'b01010101) processed_data = 8'b10000000; //in the middle then it is gray
    else processed_data = 8'b00000000; // else (so its the higher numbers) then it goes to black
 end
 
endmodule
