module vga_top (
    input  wire       clk100, btn0, sw0,
    output wire       hsync, vsync,
    output wire [3:0] vga_r, vga_g, vga_b
);
    wire feedback_raw, feedback_clk, pix_raw, pix_clk, locked;
    wire reset_async = btn0 | ~locked;
    (* ASYNC_REG = "TRUE" *) reg [1:0] release_pipe = 2'b11;

    // 100 MHz / 5 * 31.5 = 630 MHz VCO.
    // 630 MHz / 25 = 25.2 MHz pixel clock.
    MMCME2_BASE #(
        .CLKIN1_PERIOD(10.0),
        .DIVCLK_DIVIDE(5),
        .CLKFBOUT_MULT_F(31.5),
        .CLKOUT0_DIVIDE_F(25.0)
    ) pixel_mmcm (
        .CLKIN1(clk100), .RST(btn0), .PWRDWN(1'b0),
        .CLKFBIN(feedback_clk), .CLKFBOUT(feedback_raw),
        .CLKOUT0(pix_raw), .LOCKED(locked)
    );

    BUFG feedback_buf (.I(feedback_raw), .O(feedback_clk));
    BUFG pixel_buf (.I(pix_raw), .O(pix_clk));

    always @(posedge pix_clk or posedge reset_async) begin
        if (reset_async)
            release_pipe <= 2'b11;
        else
            release_pipe <= {release_pipe[0], 1'b0};
    end

    vga_core core (
        .pix_clk(pix_clk), .rst(release_pipe[1]), .grid_sw(sw0),
        .hsync(hsync), .vsync(vsync), .de(),
        .rgb({vga_r, vga_g, vga_b})
    );
endmodule
