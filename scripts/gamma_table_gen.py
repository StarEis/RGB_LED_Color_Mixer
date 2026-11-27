import matplotlib.pyplot as plt
import numpy as np

γ = 2.2

max_value = 255 #corresponds to 2^8 - 1

I_in = np.arange(0,256)

I_out = max_value * (I_in / max_value) ** γ

I_out_int = np.round(I_out)

percentage_error = 100 * np.mean(np.where(I_out != 0, np.abs(I_out - I_out_int) / I_out, 0))

print(f"percentage error: {percentage_error:.2f}% ")
print(percentage_error)

input_name = "addr_i"
output_name = "data_o"

message = ""

message += f"   case({input_name})\n"
for i in I_in:
  message += f"    8'd{i}: data_o <= 8'd{I_out_int[i]:.0f};\n"
message += f"  default: data_o <= 8'd0;\n"
message += f"  endcase"

print(message)

plt.plot((I_in), I_in )
plt.plot((I_in), I_out )
plt.plot((I_in), I_out_int )
plt.show()
