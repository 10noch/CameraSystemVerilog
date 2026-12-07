`timescale 1ns / 1ps
// Testbench for HDMIout (needs HDMI_info.sv in the same simulation).
// The frame buffer is modeled as one clock of read latency, returning the low byte of read_addr, so the pixel value
// on screen identifies which stored pixel was read. Over each full frame (800 x 525 pixel clocks) it checks:
//   640 x 480 pixels with de high, hsync low 96 clocks per line, vsync low for 2 lines,
//   inside de the pixel equals the expected stored pixel (so scaling and the one-clock delay are right),
//   red = green = blue, and outside de all colors are 0.
module HDMIouttb;
    import HDMI_info::*;
    logic                  pixel_clk = 0;
    logic [ADDR_BITS-1:0]  read_addr;
    logic [PIXEL_BITS-1:0] read_data = '0;
    logic [7:0]            red, green, blue;
    logic                  hsync, vsync, de;

    HDMIout dut (.*);

    always #20 pixel_clk = ~pixel_clk;    // 25 MHz

    always_ff @(posedge pixel_clk) read_data <= read_addr[7:0];   // BRAM model, 1-clock latency

    int          de_px = 0, hs_low = 0, vs_low = 0, bad_px = 0, bad_blank = 0, frames_ok = 0;
    bit          started = 0;
    logic [ADDR_BITS-1:0] exp_addr;

    always @(posedge pixel_clk) begin
        if (dut.x == 0 && dut.y == 0) begin
            if (started) begin
                if (de_px == 640*480 && hs_low == 96*525 && vs_low == 2*800 && bad_px == 0 && bad_blank == 0) begin
                    frames_ok++;
                    $display("frame OK: de pixels %0d, hsync low %0d, vsync low %0d", de_px, hs_low, vs_low);
                end else
                    $error("frame BAD: de=%0d hs_low=%0d vs_low=%0d bad_px=%0d bad_blank=%0d",
                           de_px, hs_low, vs_low, bad_px, bad_blank);
            end
            started = 1;  de_px = 0;  hs_low = 0;  vs_low = 0;  bad_px = 0;  bad_blank = 0;
        end
        if (started) begin
            if (de)     de_px++;
            if (!hsync) hs_low++;
            if (!vsync) vs_low++;
            exp_addr = (dut.y * ROWS / 480) * COLS + (dut.x * COLS / 640);
            if (de && dut.image_valid) begin
                if (red !== exp_addr[7:0] || green !== red || blue !== red) bad_px++;
            end else if (red !== 8'd0 || green !== 8'd0 || blue !== 8'd0) bad_blank++;
        end
    end

    initial begin
        #33604000;                        // two full frames plus a few clocks
        if (frames_ok >= 1) $display("PASS: %0d complete frames checked", frames_ok);
        else                $error("FAIL: no complete frame passed");
        $finish;
    end
endmodule