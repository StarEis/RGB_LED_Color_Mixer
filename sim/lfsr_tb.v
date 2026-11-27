`timescale 1ns / 1ps
`default_nettype none

module lfsr_tb(
);


/* 
input wire clk_i,
input wire rst_n_i,
output reg rand_o
*/
localparam C_CLK_FREQ = 1000; //hz
localparam C_CLK_PERIOD = 1_000_000_000 / C_CLK_FREQ; //ns

reg clk_s;
reg rst_n_s;

wire rand_s;

lfsr u_dut (
  .clk_i(clk_s),
  .rst_n_i(rst_n_s),
  .rand_o(rand_s)
);

initial clk_s = 0;
always #(C_CLK_PERIOD / 2) clk_s = ~clk_s;

initial begin
  rst_n_s = 0;
  @(posedge clk_s);
  #1 rst_n_s = 1;
  @(posedge clk_s);

  repeat (C_CLK_FREQ * 10) @(posedge clk_s);

  $finish;
end

endmodule
