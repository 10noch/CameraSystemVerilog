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
logic clk=0, csync, cvsync, oddeven, wea;
logic [2:0] state;
int delay_counter, sample_counter;
    controller dut (.clk(clk), .csync(csync), .cvsync(cvsync), .oddeven(oddeven), .wea(wea), .state(state), .delay_counter(delay_counter), .sample_counter(sample_counter));


initial begin
cvsync = 1'b1;
csync = 1'b1;
oddeven = 1'b0;
#5
cvsync = 1'b0;
#10
cvsync = 1'b1;
#10
csync = 1'b0;
#10
csync = 1'b1;
#20000

$finish;
end
always begin
    #1 clk = ~clk;
end
endmodule
