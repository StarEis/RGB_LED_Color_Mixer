`default_nettype none

  module hue_to_rgb(

  input wire clk_i,
  input wire rst_n_i,

  input wire [$clog2(360)-1:0] hue_i,

  output reg [7:0] hue_red_o,
  output reg [7:0] hue_green_o,
  output reg [7:0] hue_blue_o
);


always @(posedge clk_i) begin
  if(!rst_n_i) begin
    hue_red_o <= 0;
    hue_green_o <= 0;
    hue_blue_o <= 0;
    
  end else begin

    if(300 < hue_i && hue_i <= 360) begin //down
      hue_red_o <= 8'd240;
      hue_green_o <= 8'd0;
      hue_blue_o <= 240 - (hue_i - 300) * 4;

    end else if(240 < hue_i) begin //up
      hue_red_o <= (hue_i - 240) * 4;
      hue_green_o <= 8'd0;
      hue_blue_o <= 8'd240;

    end else if(180 < hue_i) begin //down
      hue_red_o <= 8'd0;
      hue_green_o <= 240 - (hue_i - 180) * 4;
      hue_blue_o <= 8'd240;

    end else if (120 < hue_i) begin //up
      hue_red_o <= 8'd0;
      hue_green_o <= 8'd240;
      hue_blue_o <= (hue_i - 120) * 4;

    end else if (60 < hue_i) begin //down
      hue_red_o <= 240 - (hue_i - 60) * 4;
      hue_green_o <= 8'd240;
      hue_blue_o <= 8'd0;
      
    end else if (0 < hue_i) begin //up
      hue_red_o <= 8'd240;
      hue_green_o <= hue_i * 4;
      hue_blue_o <= 8'd0;
    end 

  end
end

endmodule

`default_nettype wire