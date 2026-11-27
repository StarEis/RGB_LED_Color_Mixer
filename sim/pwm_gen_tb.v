`timescale 1ns / 1ps
`default_nettype none

module pwm_gen_tb;


/*
input wire clk_i,
input wire rst_n_i,

input wire [7:0] pwm_rate_i, 

output reg pwm_o
*/
localparam C_CLK_FREQ = 1000; //hz
localparam C_REQ_PWM_FREQ = 1;
localparam C_CLK_PERIOD = 1_000_000_000 /C_REQ_PWM_FREQ; //ns

reg clk_s;
reg rst_n_s;
reg [7:0] pwm_rate_s;

wire pwm_s; 

pwm_gen #(
  .G_CLK_FREQ(C_CLK_FREQ),
  .G_REQ_PWM_FREQ(C_REQ_PWM_FREQ)
) u_dut (
  .clk_i(clk_s),
  .rst_n_i(rst_n_s),
  
  .pwm_rate_i(pwm_rate_s),

  .pwm_o(pwm_s)
);

initial clk_s = 0;
always #(C_CLK_PERIOD / 2 ) clk_s = ~clk_s;

task test; 
  input [7:0] pwm;
  begin
    pwm_rate_s = pwm;
    repeat (C_CLK_FREQ * 10) @(posedge clk_s);
    
  end
endtask

initial begin
  rst_n_s = 0;
  pwm_rate_s = 0;
  @(posedge clk_s);
  #1 rst_n_s = 1;
  @(posedge clk_s);

  test(8'd0); // 0%
  @(posedge clk_s); 
  
  test(8'd63); //25%
  @(posedge clk_s); 

  test(8'd127); // 50%
  @(posedge clk_s);

  test(8'd191); // 75%
  @(posedge clk_s);

  test(8'd255); // 100%
  @(posedge clk_s);

  $finish;
end

endmodule
