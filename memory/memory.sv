//COMMMEMENENENENENENNENENTTTTTTT ALSO IN "apendix A" yes it's mistyped there are stpes you have to do and then
// it creates code that looks like the green text and then we have to copy it into our block

//COMMMEMENENENENENENNENENTTTTTTT ALSO IN "apendix A" yes it's mistyped there are stpes you have to do and then
// it creates code that looks like the green text and then we have to copy it into our block

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 06:23:13 PM
// Design Name: 
// Module Name: memory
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


module memory(
    input logic clk,
    input logic sample_valid,
    input logic [11:0] sample_data,
    input logic wea,
    output logic [7:0] display_data,
    output logic [1:0] state
);

typedef enum logic [1:0]{
    WAIT_W,
    WAIT_S,
    SAVE
} state_t;

state_t state = WAIT_W;
state_t next_state;

always_ff @(posedge clk) begin
    state <= next_state;
end

always_comb begin
    case(state)
        WAIT_W: begin
            if(wea == 1'b1) next_state = WAIT_S;
            else next_state = WAIT_W;
        end
        WAIT_S: begin
            if(sample_valid == 1'b1) next_state = SAVE;
            else next_state = WAIT_S;
        end
        SAVE: begin next_state = WAIT_W;
        end
        default: next_state = WAIT_W;
    endcase
end

always_comb begin
    case(state)
        WAIT_W:;
        WAIT_S:;
        SAVE: begin display_data <= sample_data[11:3];
        end
    endcase
end

endmodule
