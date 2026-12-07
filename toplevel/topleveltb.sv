`timescale 1ns / 1ps
 
module topleveltb;
    import HDMI_info::*;
 
    localparam real LINE_NS         = 63500.0;
    localparam real HSYNC_NS        = 4700.0;
    localparam int  LINES_PER_FIELD = 262;
    localparam int  VSYNC_LINES     = 3;
 
    logic clk = 0;
    logic vauxp0 = 0, vauxn0 = 0;
    logic csync = 1, cvsync = 1, oddeven = 0;
    logic [1:0] sw = 2'b00;
    logic hdmi_clk_p, hdmi_clk_n;
    logic [2:0] hdmi_tx_p, hdmi_tx_n;
 
    toplevel dut (.*);
 
    always #5 clk = ~clk;
 
    int writes = 0;
    always @(posedge clk) if (dut.bram_we) writes++;
 
    task automatic video_line(input bit vsync_low);
        cvsync = !vsync_low;
        csync  = 0;
        #(HSYNC_NS);
        csync  = 1;
        #(LINE_NS - HSYNC_NS);
    endtask
 
    task automatic video_field(input bit odd);
        oddeven = odd;
        for (int l = 0; l < LINES_PER_FIELD; l++)
            video_line(l < VSYNC_LINES);
    endtask
 
    int field_writes [3];
 
    initial begin
        #2000;
        for (int f = 0; f < 3; f++) begin
            writes = 0;
            video_field(f % 2);
            field_writes[f] = writes;
            $display("field %0d (oddeven=%0d): %0d BRAM writes", f, f % 2, field_writes[f]);
        end
        if (field_writes[0] == DEPTH && field_writes[1] == 0 && field_writes[2] == DEPTH)
            $display("PASS: %0d writes in each even field, none in the odd field", DEPTH);
        else
            $display("FAIL: expected %0d, 0, %0d writes", DEPTH, DEPTH);
        $finish;
    end
endmodule