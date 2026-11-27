`timescale 1ns / 1ps
`default_nettype none

module color_mixer_controller_tb(

);

reg clk_s;
reg rst_n_s;
reg [1:0] mode_s;

reg limit_duty_s;
reg gamma_correction_s;

reg red_i_s;
reg green_i_s;
reg blue_i_s;

wire [7:0] red_o_s;
wire [7:0] green_o_s;
wire [7:0] blue_o_s;

wire [3:0] status_s; 

localparam C_CLK_FREQ = 100_000; // hz
localparam C_CLK_PERIOD = 1_000_000_000 / C_CLK_FREQ; // ns 

color_mixer_controller #(.G_CLK_FREQ(C_CLK_FREQ)) U_DUT (
  .clk_i(clk_s),
  .rst_n_i(rst_n_s),

  .mode_i(mode_s),

  .limit_duty_i(limit_duty_s),
  .gamma_correction_i(gamma_correction_s),

  .red_i(red_i_s),
  .green_i(green_i_s),
  .blue_i(blue_i_s),

  .red_o(red_o_s),
  .green_o(green_o_s),
  .blue_o(blue_o_s),

  .status_o(status_s)
);


initial clk_s = 0;
always #(C_CLK_PERIOD / 2) clk_s = !clk_s;

initial begin
  rst_n_s = 0; mode_s = 2'b00; limit_duty_s = 0; gamma_correction_s = 0; 
  red_i_s = 0; green_i_s = 0; blue_i_s = 0; 
  @(posedge clk_s);
  #1 rst_n_s = 1;
  @(posedge clk_s);

  red_i_s = 1;
  repeat (C_CLK_FREQ) @(posedge clk_s);
  green_i_s = 1; red_i_s = 0;
  repeat (C_CLK_FREQ) @(posedge clk_s);
  blue_i_s = 1; green_i_s = 0;
  repeat (C_CLK_FREQ) @(posedge clk_s);
  blue_i_s = 0;

  mode_s = 2'b01; 

  red_i_s = 1;
  repeat (C_CLK_FREQ) @(posedge clk_s);
  green_i_s = 1; red_i_s = 0;
  repeat (C_CLK_FREQ) @(posedge clk_s);
  blue_i_s = 1; green_i_s = 0;
  repeat (C_CLK_FREQ) @(posedge clk_s);
  blue_i_s = 0;

  mode_s = 2'b10;
  repeat(C_CLK_FREQ * 6 + 1) @(posedge clk_s);
  mode_s = 2'b11;
  repeat(C_CLK_FREQ * 2) @(posedge clk_s);

  $finish;

end

endmodule

`default_nettype wire