`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 05:45:04 PM
// Design Name: 
// Module Name: controllertb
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


module controllertb(
    );
logic clk=0, hsync, vsync, oddeven, wea;
logic [2:0] state;
int delay_counter, sample_counter;
controller dut (.clk(clk), .hsync(hsync), .vsync(vsync), .oddeven(oddeven), .wea(wea), .state(state), .delay_counter(delay_counter), .sample_counter(sample_counter));


initial begin
vsync = 1'b1;
hsync = 1'b1;
oddeven = 1'b0;
#5
vsync = 1'b0;
#10
vsync = 1'b1;
#10
hsync = 1'b0;
#10
hsync = 1'b1;
#20000

$finish;
end
always begin
    #1 clk = ~clk;
end
endmodule
