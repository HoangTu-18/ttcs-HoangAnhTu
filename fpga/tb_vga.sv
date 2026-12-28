`timescale 1ps / 1ps
module tb_vga;
    localparam integer LINE = 800;
    localparam integer FRAME = 800 * 525;
    reg pix_clk = 0;
    reg rst = 1;
    reg grid_sw = 0;
    wire hsync, vsync, de;
    wire [11:0] rgb;
    reg [11:0] bars [0:7];
    integer frame, n, px, py;
    integer h_low, v_low, active_pixels;
    reg expected_h, expected_v, expected_de;
    reg [11:0] expected_rgb;
    integer stats;

    always #19841 pix_clk = ~pix_clk;

    vga_core dut (.*);

    task check_reset;
        begin
            if ({hsync, vsync, de, rgb} !== {3'b110, 12'h000})
                $fatal(1, "Reset output mismatch");
        end
    endtask

    initial begin
        // Reference values while reset is asserted, before the first sample.
        frame = 0;
        n = 0;
        px = 0;
        py = 0;
        h_low = 0;
        v_low = 0;
        active_pixels = 0;
        expected_h = 1'b1;
        expected_v = 1'b1;
        expected_de = 1'b0;
        expected_rgb = 12'h000;

        bars[0] = 12'hFFF;
        bars[1] = 12'hFF0;
        bars[2] = 12'h0FF;
        bars[3] = 12'h0F0;
        bars[4] = 12'hF0F;
        bars[5] = 12'hF00;
        bars[6] = 12'h00F;
        bars[7] = 12'h000;
        stats = $fopen("vga_checks.csv", "w");
        if (!stats) $fatal(1, "Cannot open vga_checks.csv");
        $fdisplay(stats, "frame,pattern,hsync_low_ticks,vsync_low_ticks,active_pixels");
        repeat (3) @(negedge pix_clk);
        check_reset();
        rst = 0;

        for (frame = 0; frame < 3; frame = frame + 1) begin
            h_low = 0;
            v_low = 0;
            active_pixels = 0;

            for (n = 0; n < FRAME; n = n + 1) begin
                @(negedge pix_clk);
                px = n % LINE;
                py = n / LINE;
                expected_h = !(px >= 656 && px <= 751);
                expected_v = !(py == 490 || py == 491);
                expected_de = px <= 639 && py <= 479;

                if (!expected_de)
                    expected_rgb = 12'h000;
                else if (frame != 1)
                    expected_rgb = bars[px / 80];
                else if ((px % 32) < 2 || (py % 32) < 2
                         || px >= 638 || py >= 478)
                    expected_rgb = 12'hFFF;
                else
                    expected_rgb = 12'h113;

                if ({hsync, vsync, de, rgb} !==
                    {expected_h, expected_v, expected_de, expected_rgb})
                    $fatal(1, "Mismatch frame=%0d x=%0d y=%0d rgb=%h expected=%h",
                           frame, px, py, rgb, expected_rgb);

                h_low = h_low + !hsync;
                v_low = v_low + !vsync;
                active_pixels = active_pixels + de;

                if (n == 1000 && frame < 2)
                    grid_sw = (frame == 0);
            end

            $fdisplay(stats, "%0d,%0s,%0d,%0d,%0d", frame,
                      frame == 1 ? "Grid" : "Color bar",
                      h_low, v_low, active_pixels);
            $display("PASS frame %0d: HS=%0d VS=%0d DE=%0d",
                     frame, h_low, v_low, active_pixels);
        end

        rst = 1;
        @(negedge pix_clk);
        check_reset();
        $fclose(stats);
        $display("PASS: 1260000 pixel ticks, switching in both directions, reset");
        $finish;
    end
endmodule
