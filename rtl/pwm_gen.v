`default_nettype none

module pwm_gen #( 
  parameter integer G_CLK_FREQ = 125_000_000,
  parameter integer G_REQ_PWM_FREQ = 10_000
) (

  input wire clk_i,
  input wire rst_n_i,

  input wire [7:0] pwm_rate_i, 

  output reg pwm_o

);
/*
pwm frequency is Clk frequency divided by the 2 to the power of the bit length times prescaler

f_pwm = f_clk/ (PRESCALE * 2^n). Assume f_pwm, f_clk and n are known

PRESCALE = f_clk / (f_pwm * 2^n)
*/

localparam C_PRESCALE = G_CLK_FREQ / (G_REQ_PWM_FREQ * 256); // n = 8

reg [$clog2(C_PRESCALE)-1:0] prescale_cnt_s;
reg [7:0] pwm_cnt_s;

reg [7:0] current_rate_s;

always @(posedge clk_i) begin
  if(!rst_n_i) begin
    prescale_cnt_s <= 0;
    pwm_cnt_s <= 0;
    current_rate_s <= 8'd0;
    pwm_o <= 1'b0;
  end else begin
    prescale_cnt_s <= prescale_cnt_s + 1;

    if(pwm_cnt_s == 0) begin
      current_rate_s <= pwm_rate_i;
    end

    if(prescale_cnt_s == C_PRESCALE - 1) begin
      prescale_cnt_s <= 0;
      pwm_cnt_s <= pwm_cnt_s + 1;
    end

    if(pwm_cnt_s < current_rate_s) begin
      pwm_o <= 1'b1;
    end else begin
      pwm_o <= 1'b0;
    end
  end

end

endmodule
