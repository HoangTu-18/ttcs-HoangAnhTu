`timescale 1ps / 1ps
module vga_core (
    input  wire        pix_clk, rst, grid_sw,
    output reg         hsync, vsync, de,
    output reg  [11:0] rgb
);
    reg [9:0] x, y;
    (* ASYNC_REG = "TRUE" *) reg [1:0] sw_pipe;
    reg grid_mode;
    reg [11:0] color;
    wire active = (x < 10'd640) && (y < 10'd480);
    wire grid_line = (x[4:0] < 5'd2) || (y[4:0] < 5'd2)
                   || (x >= 10'd638) || (y >= 10'd478);

    always @* begin
        if (grid_mode)        color = grid_line ? 12'hFFF : 12'h113;
        else if (x < 10'd80)  color = 12'hFFF;
        else if (x < 10'd160) color = 12'hFF0;
        else if (x < 10'd240) color = 12'h0FF;
        else if (x < 10'd320) color = 12'h0F0;
        else if (x < 10'd400) color = 12'hF0F;
        else if (x < 10'd480) color = 12'hF00;
        else if (x < 10'd560) color = 12'h00F;
        else                 color = 12'h000;
    end

    always @(posedge pix_clk) begin
        if (rst) begin
            x <= 10'd0;
            y <= 10'd0;
            sw_pipe <= 2'b00;
            grid_mode <= 1'b0;
            hsync <= 1'b1;
            vsync <= 1'b1;
            de <= 1'b0;
            rgb <= 12'h000;
        end else begin
            sw_pipe <= {sw_pipe[0], grid_sw};
            hsync <= !((x >= 10'd656) && (x < 10'd752));
            vsync <= !((y >= 10'd490) && (y < 10'd492));
            de <= active;
            rgb <= active ? color : 12'h000;

            if (x == 10'd799) begin
                x <= 10'd0;
                if (y == 10'd524) begin
                    y <= 10'd0;
                    grid_mode <= sw_pipe[1];
                end else begin
                    y <= y + 10'd1;
                end
            end else begin
                x <= x + 10'd1;
            end
        end
    end
endmodule
