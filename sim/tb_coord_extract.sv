`timescale 1ns / 1ps

module tb_coord_extract;
    logic clk = 0, reset = 1;
    logic [9:0] x_pixel = 0, y_pixel = 0;
    logic de = 0, frame_tick = 0;
    logic [15:0] cam_rgb = 0;
    logic [ 8:0] cx;
    logic [ 7:0] cy;
    logic cvalid, c_update, is_red;

    coord_extract dut (.*);

    always #5 clk = ~clk;  // 100MHz

    initial begin
        repeat (3) @(negedge clk);
        reset = 0;

        de = 1;
        for (int y = 0; y < 240; y++) begin
            for (int x = 0; x < 320; x++) begin
                x_pixel = x;
                y_pixel = y;
                cam_rgb = (x >= 100 && x < 120 && y >= 50 && y < 60)
                          ? 16'hF800 : 16'h0000;
                repeat (4) @(negedge clk);
            end
        end

        de = 0;
        cam_rgb = 0;
        x_pixel = 0;
        y_pixel = 480;
        frame_tick = 1;
        @(negedge clk);
        frame_tick = 0;

        @(posedge c_update);
        #1;
        $display("cx=%0d cy=%0d cvalid=%0d count=%0d", cx, cy, cvalid,
                 dut.div_count);
        $finish;
    end
endmodule
