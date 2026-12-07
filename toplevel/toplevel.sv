`timescale 1ns / 1ps
module toplevel
        import HDMI_info::*; // Header include
(
        input logic clk,
        input logic vauxp0,               // Analog positive: Pmod JA pin 1 (B13)
        input logic vauxn0,               // Analog negative: Pmod JA pin 2 (A13)

        //for the controller
        input logic csync, //for the controler hsync
        input logic cvsync,
        input logic oddeven,

        input logic [1:0] sw,

        output logic       hdmi_clk_p, hdmi_clk_n,
        output logic [2:0] hdmi_tx_p,  hdmi_tx_n
    );

        logic [11:0] sample;
        logic sample_valid, wea;
        logic [7:0] display_data;
        logic pixel_clk, pix_locked;

        logic csync_s, cvsync_s, oddeven_s;
        logic [2:0] ctrl_state;
        logic [1:0] mem_state;

        clk_wiz_0 pix_pll (.clk_in1(clk), .clk_out1(pixel_clk), .locked(pix_locked));

        input_sync sync_in (.clk, .csync, .cvsync, .oddeven, .csync_s, .cvsync_s, .oddeven_s);

        xadc_capture block1 (.clk(clk), .vauxp0(vauxp0), .vauxn0(vauxn0), .sample(sample), .sample_valid(sample_valid));

        controller block2 (.clk(clk), .csync(csync_s), .cvsync(cvsync_s), .oddeven(oddeven_s), .wea(wea), .state(ctrl_state));

        memory block3 (.clk(clk), .sample(sample), .sample_valid(sample_valid), .wea(wea), .display_data(display_data), .state(mem_state));

        logic                 bram_we;
        logic [ADDR_BITS-1:0] write_addr, read_addr;
        logic [7:0]           write_data, read_data;

        frame_writer writer (.clk, .cvsync(cvsync_s), .wea, .ctrl_state, .mem_state, .display_data,
                             .bram_we, .write_addr, .write_data);

        HDMI_data frame_buffer (
            .clka (clk),        .ena (1'b1), .wea (bram_we),
            .addra(write_addr), .dina(write_data),
            .clkb (pixel_clk),  .addrb(read_addr), .doutb(read_data)
        );

        logic [7:0] processed_data, shown_data, final_data;
        alu block5 (.display_data(read_data), .processed_data(processed_data));
        assign shown_data = sw[0] ? processed_data : read_data;

        logic [ADDR_BITS-1:0] spot_addr;
        bright_spot spot (.clk, .bram_we, .write_addr, .write_data, .spot_addr);
        spot_overlay overlay (.pixel_clk, .enable(sw[1]), .read_addr, .spot_addr,
                              .pixel_in(shown_data), .pixel_out(final_data));

        logic [7:0] red, green, blue;
        logic hsync, vsync, de;
        HDMIout block4 (.pixel_clk(pixel_clk), .read_addr(read_addr), .read_data(final_data), .red(red),
            .green(green), .blue(blue), .hsync(hsync), .vsync(vsync), .de(de));

        rgb2dvi #(.kClkPrimitive("MMCM"), .kClkRange(5)) hdmi_tx (
            .TMDS_Clk_p (hdmi_clk_p),  .TMDS_Clk_n (hdmi_clk_n),
            .TMDS_Data_p(hdmi_tx_p),   .TMDS_Data_n(hdmi_tx_n),
            .aRst       (~pix_locked), .aRst_n (1'b1),
            .vid_pData  ({red, green, blue}),
            .vid_pVDE   (de), .vid_pHSync (hsync), .vid_pVSync (vsync),
            .PixelClk   (pixel_clk),   .SerialClk (1'b0)
        );
endmodule
