package HDMI_info;
    parameter int COLS   = 48;  // Set your # of samples/row
    parameter int ROWS   = 48;  // Set your # of rows
    parameter bit COLOR  = 0;   // 0 = grayscale, 1 = RGB (BRAM width must match PIXEL_BITS)
    parameter bit EXPAND = 0;   // 0 = upper_left, 1 = Full screen

    localparam int DEPTH      = ROWS * COLS;
    localparam int PIXEL_BITS = COLOR ? 24 : 8;
    localparam int ADDR_BITS  = $clog2(DEPTH);
endpackage