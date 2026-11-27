`default_nettype none

module lfsr #( 
  parameter integer G_SEED = 32'b1101_1001_1000_0000_0101_0110_0010_1111
) (
  input wire clk_i,
  input wire rst_n_i,

  output reg rand_o
);

reg [31:0] sequence_s;

always @(posedge clk_i) begin
  if(!rst_n_i) begin
    sequence_s <= G_SEED;
    rand_o <= 0;
  end else begin
    //taps 31-0 21-10
    sequence_s <= {sequence_s[31] ^ sequence_s[0] ^ sequence_s[21] ^ sequence_s[10], {sequence_s[31:1]}};
    rand_o <= sequence_s[0];

  end
end

endmodule

`default_nettype wire
