`default_nettype none

module color_mixer_controller #( 
  parameter integer G_CLK_FREQ = 125_000_000
) (
  input wire clk_i,
  input wire rst_n_i,

  input wire [1:0] mode_i,

  input wire limit_duty_i,
  input wire gamma_correction_i,

  input wire red_i,
  input wire green_i,
  input wire blue_i,

  input wire rst_pattern_i,

  output reg [$clog2(255)-1:0] red_o,
  output reg [$clog2(255)-1:0] green_o,
  output reg [$clog2(255)-1:0] blue_o,

  output reg [3:0] status_o
);

reg [$clog2(255)-1:0] red_s;
reg [$clog2(255)-1:0] green_s;
reg [$clog2(255)-1:0] blue_s;


localparam C_MANUAL = 2'b00, C_BREATHING = 2'b01, C_COLOR_WHEEL = 2'b10, C_CANDLE = 2'b11;

reg [1:0] current_mode_s;

localparam C_RED = 2'b00, C_GREEN = 2'b01, C_BLUE = 2'b10;

reg [1:0] current_color_s;

reg [$clog2(G_CLK_FREQ / 60 )-1:0] cnt_s;
localparam integer C_60_HZ = $floor(G_CLK_FREQ / 60);
localparam integer C_256_HZ = $floor(G_CLK_FREQ / 256);

reg first_half_s;

wire [7:0] red_data_s;
gamma_rom U_RED_ROM (
  .clk_i(clk_i),
  .addr_i(red_s),
  .data_o(red_data_s)
);

wire [7:0] green_data_s;
gamma_rom U_GREEN_ROM (
  .clk_i(clk_i),
  .addr_i(green_s),
  .data_o(green_data_s)
);

wire [7:0] blue_data_s;
gamma_rom U_BLUE_ROM (
  .clk_i(clk_i),
  .addr_i(blue_s),
  .data_o(blue_data_s)
);

reg [$clog2(360)-1:0] hue_s;

wire [7:0] hue_red_s;
wire [7:0] hue_green_s;
wire [7:0] hue_blue_s;

hue_to_rgb U_HUE (
  .clk_i(clk_i),
  .rst_n_i(rst_n_i),
  .hue_i(hue_s), 
  .hue_red_o(hue_red_s),
  .hue_green_o(hue_green_s),
  .hue_blue_o(hue_blue_s)
);

wire lfsr_s;
lfsr U_LFSR (
  .clk_i(clk_i),
  .rst_n_i(rst_n_i),
  .rand_o(lfsr_s)
);

always @(posedge clk_i) begin

  if(!rst_n_i) begin
    current_mode_s <= C_MANUAL;
    current_color_s <= 0;
    red_o <= 0;
    green_o <= 0;
    blue_o <= 0;
    status_o <= 0;

    red_s <= 0;
    green_s <= 0;
    blue_s <= 0;

    hue_s <= 0;

    current_color_s <= C_RED;

    first_half_s <= 1'b1;

    cnt_s <= 0;

  end else begin
    if(current_mode_s != mode_i || rst_pattern_i) begin
      red_s <= 0;
      green_s <= 0;
      blue_s <= 0;
      cnt_s <= 0;
    end
    current_mode_s = mode_i;
    

    case (current_mode_s)
      C_MANUAL: begin
        if(red_i) begin
          red_s = red_s + 8'd32;
          
          status_o <= {red_s >= 191, red_s >= 127, red_s >= 63, red_s >= 0};
        end

        if(green_i) begin
          green_s = green_s + 8'd32;

          status_o <= {green_s >= 191, green_s >= 127, green_s >= 63, green_s >= 0};
        end

        if(blue_i) begin
          blue_s = blue_s + 8'd32;
          
          status_o <= {blue_s >= 191, blue_s >= 127, blue_s >= 63, blue_s >= 0};
        end


      end

      C_BREATHING: begin
        cnt_s <= cnt_s + 1;
        

        if(red_i) current_color_s <= C_RED;
        if(blue_i) current_color_s <= C_BLUE; 
        if(green_i) current_color_s <= C_GREEN;

        if(cnt_s >= C_256_HZ) begin
          cnt_s <= 0;

          case (current_color_s)
            C_RED: begin
              if(first_half_s) begin
                red_s <= red_s + 8'd1; green_s <= 0; blue_s <= 0;
                status_o <= {red_s >= 191, red_s >= 127, red_s >= 63, red_s >= 0};
                if(red_s == 8'd254) begin
                  first_half_s <= ~first_half_s; 
                end
              end else begin
                red_s <= red_s - 8'd1; green_s <= 0; blue_s <= 0;
                status_o <= {red_s >= 191, red_s >= 127, red_s >= 63, red_s >= 0};
                if(red_s == 8'd1) begin
                  first_half_s <= ~first_half_s; 
                end
              end
            end 

            C_GREEN: begin
              if(first_half_s) begin
                red_s <= 0; green_s <= green_s + 8'd1; blue_s <= 0;
                status_o <= {green_s >= 191, green_s >= 127, green_s >= 63, green_s >= 0};
                if(green_s == 8'd254) begin
                  first_half_s <= ~first_half_s; 
                end
              end else begin
                red_s <= 0; green_s <= green_s - 8'd1; blue_s <= 0;
                status_o <= {green_s >= 191, green_s >= 127, green_s >= 63, green_s >= 0};
                if(green_s == 8'd1) begin
                  first_half_s <= ~first_half_s; 
                end
              end
            end

            C_BLUE: begin
              if(first_half_s) begin
                red_s <= 0; green_s <= 0; blue_s <= blue_s + 8'd1;
                status_o <= {blue_s >= 191, blue_s >= 127, blue_s >= 63, blue_s >= 0};
                if(blue_s == 8'd254) begin
                  first_half_s <= ~first_half_s; 
                end
              end else begin
                red_s <= 0; green_s <= 0; blue_s <= blue_s - 8'd1;
                status_o <= {blue_s >= 191, blue_s >= 127, blue_s >= 63, blue_s >= 0};
                if(blue_s == 8'd1) begin
                  first_half_s <= ~first_half_s; 
                end
              end
            end 
          endcase 

        end
      end

      C_COLOR_WHEEL: begin
        
        cnt_s <= cnt_s + 1;
        if(cnt_s >= C_60_HZ) begin
          cnt_s <= 0;
          hue_s <= hue_s + 1;
          
          if(hue_s > 359) begin
            hue_s <= 0;
          end

          status_o <= {hue_s >= 270, hue_s >= 180, hue_s >= 90, hue_s >= 0};
        end 

        red_s <= hue_red_s;
        green_s <= hue_green_s;
        blue_s <= hue_blue_s;
        
      end

      C_CANDLE: begin 
        cnt_s <= cnt_s + 1;

        if(cnt_s >= C_60_HZ) begin
           if(lfsr_s) begin
            red_s <= 8'd255;
            green_s <= 8'd141;
            blue_s <= 8'd0;
          end else begin
            red_s <= 0;
            green_s <= 0;
            blue_s <= 0;
          end
        end
        status_o <= 4'd0;
        
      end 
    endcase

    if(gamma_correction_i) begin
      red_o <= red_data_s;
      green_o <= green_data_s;
      blue_o <= blue_data_s;
      if(limit_duty_i) begin
        red_o <= (red_data_s < 64) ? red_data_s : 8'd64;
        green_o <= (green_data_s < 64) ? green_data_s : 8'd64;
        blue_o <= (blue_data_s < 64) ? blue_data_s : 8'd64;
      end
    end else begin
      red_o <= red_s;
      green_o <= green_s;
      blue_o <= blue_s;
      if(limit_duty_i) begin
        red_o <= (red_s < 64) ? red_s : 8'd64;
        green_o <= (green_s < 64) ? green_s : 8'd64;
        blue_o <= (blue_s < 64) ? blue_s : 8'd64;
      end
    end
  end



end


endmodule

`default_nettype wire
