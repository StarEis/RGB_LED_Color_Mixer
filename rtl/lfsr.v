`default_nettype none

module lfsr #( 
  parameter integer G_SEED = 32'b1101_1001_1000_0000_0101_0110_0010_1111,
  parameter integer G_BIT_CNT = 32,
  parameter integer G_BIT_OUT_CNT = 16,
  parameter integer G_TAP_AMOUNT = 4
) (
  input wire clk_i,
  input wire rst_n_i,

  output reg [G_BIT_OUT_CNT-1:0] rand_o
);

reg [G_BIT_CNT-1:0] sequence_s;
integer i;
reg [G_BIT_CNT-1:0] mask_s;

wire [G_BIT_OUT_CNT-1:0] feedback_s = ^(sequence_s & mask_s);

always @(posedge clk_i) begin
  if(!rst_n_i) begin
    sequence_s <= G_SEED;
    rand_o <= 0;
    mask_s <= 0;
  end else begin
    for (i = 0; i < G_TAP_AMOUNT / 2; i = i + 1) begin
      mask_s[G_BIT_CNT-1 - 1] <= 1'b1;
      mask_s[i] <= 1'b1;
    end

    if(sequence_s == 0) begin
      sequence_s <= G_SEED;
    end else begin
      sequence_s = {feedback_s, G_BIT_OUT_CNT[G_BIT_CNT-G_BIT_OUT_CNT-1:0]};
    end 

    rand_o <= sequence_s;


  end
end

endmodule

`default_nettype wire
