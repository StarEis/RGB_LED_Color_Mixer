`timescale 1ns / 1ps
`default_nettype none

module hue_to_rgb_tb(

);
/*
input wire clk_i,
input wire rst_n_i,

input wire hue_i,

output reg [7:0] hue_red_o,
output reg [7:0] hue_green_o,
output reg [7:0] hue_blue_o
*/

localparam C_CLK_FREQ = 1000;
localparam C_CLK_PERIOD = 1_000_000_000 / C_CLK_FREQ;

reg clk_s;
reg rst_n_s;
reg [$clog2(360)-1:0] hue_s;

wire [7:0] hue_red_s;
wire [7:0] hue_green_s;
wire [7:0] hue_blue_s;

hue_to_rgb u_dut (
  .clk_i(clk_s),
  .rst_n_i(rst_n_s),
  .hue_i(hue_s),
  .hue_red_o(hue_red_s),
  .hue_green_o(hue_green_s),
  .hue_blue_o(hue_blue_s)
);

initial clk_s = 0;
always #(C_CLK_PERIOD / 2 ) clk_s = ~clk_s;

initial begin
  rst_n_s = 0; hue_s = 0;
  @(posedge clk_s);
  rst_n_s = 1;
  repeat (359) begin
    @(posedge clk_s); hue_s = hue_s + 1;
  end

  $finish;
end

endmodule

`default_nettype wire