`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 03:59:01 PM
// Design Name: 
// Module Name: controller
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


module controller
    import HDMI_info::*; // Header include
    (
    input logic clk,
    input logic csync,
    input logic cvsync,
    input logic oddeven, // just go when 0, doesn't really actually matter
    output logic wea,
    output logic [2:0] state, // for tb debugging
    output int delay_counter,
    output int sample_counter
    );
 
 // delay counters
 int write_counter;
 int delay_counter;  
 int sample_counter; 

// states for controller
typedef enum logic [2:0]{
    WAIT_VSYNC_L,
    WAIT_VSYNC_H,
    WAIT_HSYNC_L,
    HSYNC_DELAY,
    WRITE_ON,
    WRITE_OFF,
    WRITE_DELAY
}state_t;


state_t state = WAIT_VSYNC_L;
state_t next_state;


// to change to next state
always_ff @(posedge clk) begin
    state <= next_state;
end

// transition logic
always_comb begin
    case(state)
       WAIT_VSYNC_L: begin
           if(cvsync == 1'b0) next_state = WAIT_VSYNC_H; // when vsync goes low, then go to the next state where we wait for vsync to be high
            else next_state = WAIT_VSYNC_L;
       end
       WAIT_VSYNC_H: begin
           if(cvsync == 1'b1) next_state = WAIT_HSYNC_L; // if v sync is high, then next state, we start waiting for h sync to go low
            else next_state = WAIT_VSYNC_H;
       end
       WAIT_HSYNC_L: begin
           if(cvsync == 1'b0) next_state = WAIT_VSYNC_H; //if vsync happens to go low, then we start waiting for it to go back high (cause hsync signal wouldn't be hsync)
           else if(csync == 1'b0) next_state = HSYNC_DELAY; //if ysync is low, then we start waiting the 9.4 microseconds until the data starts
            else next_state = WAIT_HSYNC_L;
       end
       HSYNC_DELAY: begin
           if(cvsync == 1'b0) next_state = WAIT_VSYNC_H; // if vsync is low, then we start waiting for it to go back high
            else if(delay_counter == 945) next_state = WRITE_ON; //if the delay counter reaches 945 it has been 9.45 microseconds. we have to wait a minimum of 9.4 microseconds but we're waiting 9.45 to give it a smidgen of extra buffer
            else next_state = HSYNC_DELAY;
       end
       WRITE_ON: begin
           if(cvsync == 1'b0) next_state = WAIT_VSYNC_H; //if vysnc went low, then we stop and we start waiting for it to go back high
            else if (write_counter == 4) next_state = WRITE_OFF; //otherwise we immeidately go to turn write off
            else next_state = WRITE_ON;
       end
       WRITE_OFF: begin
           if(cvsync == 1'b0) next_state = WAIT_VSYNC_H; //if vsync is low then we stop and we start waiting for it to go back high
            else next_state = WRITE_DELAY; //otherwise we immeidately go to the delay
       end
       WRITE_DELAY: begin
           if(cvsync == 1'b0) next_state = WAIT_VSYNC_H; //if vsync went low then stop what we're doing and wait for it to go back to high
            else if(delay_counter == 105) next_state = WRITE_ON; //wait until delay counter reaches 105 before we sample again by turning write on
            else if (sample_counter == 48) next_state = WAIT_HSYNC_L;//if we have 48 samples, that is enough samples for the row and we stop an wait for the next row by waiting for hsync to be low
            else next_state = WRITE_DELAY;
       end
       default: next_state = WAIT_VSYNC_L;
    endcase
end
    
// depending on what the state is, then we do stuff
always_ff @ (negedge clk) begin
    case(state)
        WAIT_VSYNC_L:;
        WAIT_VSYNC_H:; 
        WAIT_HSYNC_L: begin sample_counter <= 0; delay_counter <= 0;
        end
        HSYNC_DELAY: begin delay_counter <= delay_counter + 1;
        end
        WRITE_ON: begin delay_counter <= 0; write_counter <= write_counter + 1;
            if(oddeven == 1'b0) wea <= 1'b1;
            else wea <= 1'b0;
        end
        WRITE_OFF: begin wea <= 1'b0; sample_counter <= sample_counter + 1;
        end
        WRITE_DELAY: begin delay_counter <= delay_counter + 1; write_counter <= 0;
        end
    endcase
end
endmodule
