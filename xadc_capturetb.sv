`timescale 1ns / 1ps
// Testbench for xadc_capture.
// This file primarily exists to mimic how the demo would actually function.
module xadc_wiz_0 (
    input  logic        dclk_in,
    input  logic        vauxp0, vauxn0,
    input  logic [6:0]  daddr_in,
    input  logic        den_in,
    input  logic [15:0] di_in,
    input  logic        dwe_in,
    input  logic        vp_in, vn_in,
    output logic [15:0] do_out      = '0,
    output logic        drdy_out    = 1'b0,
    output logic        eoc_out     = 1'b0,
    output logic        busy_out,
    output logic [4:0]  channel_out,
    output logic        eos_out,
    output logic        alarm_out
);
    assign busy_out = 1'b0;  assign channel_out = 5'd0;  assign eos_out = 1'b0;  assign alarm_out = 1'b0;

    int          cnt      = 0;
    int          wait_cnt = 0;
    logic [11:0] conv     = 12'h123;      // first conversion result

    always_ff @(posedge dclk_in) begin
        cnt      <= (cnt == 103) ? 0 : cnt + 1;
        eoc_out  <= (cnt == 102);
        drdy_out <= 1'b0;
        if (den_in) begin
            wait_cnt <= 3;                // DRP read takes three clocks
        end else if (wait_cnt > 0) begin
            wait_cnt <= wait_cnt - 1;
            if (wait_cnt == 1) begin
                drdy_out <= 1'b1;
                do_out   <= {conv, 4'h0};  
                conv     <= conv + 12'h111;
            end
        end
    end
endmodule

module xadc_capturetb;
    logic        clk = 0;
    logic        vauxp0 = 0, vauxn0 = 0;
    logic [11:0] sample;
    logic        sample_valid;

    xadc_capture dut (.*);

    always #5 clk = ~clk;                 // 100 MHz

    logic [11:0] expected   = 12'h123;
    logic        prev_valid = 1'b0;
    int          pulses = 0, errors = 0;

    always @(posedge clk) begin
        prev_valid <= sample_valid;
        if (sample_valid && prev_valid) begin
            errors++;  $error("sample_valid stayed high for more than one clock");
        end
        if (sample_valid) begin
            if (sample !== expected) begin
                errors++;  $error("sample = %h, expected %h", sample, expected);
            end
            expected <= expected + 12'h111;
            pulses++;
        end
    end

    initial begin
        #30000;                           // about 28 conversions
        if (pulses >= 20 && errors == 0) $display("PASS: %0d samples captured, top 12 bits correct, valid is 1 clock wide", pulses);
        else                             $error("FAIL: pulses = %0d, errors = %0d", pulses, errors);
        $finish;
    end
endmodule