# Runs every testbench of the RGB LED Color Mixer in behavioral simulation.
# Run scripts/build.tcl first (it creates the project), then from the repository root:
#   vivado -mode batch -source scripts/sim.tcl

set repo_dir [file normalize [file join [file dirname [info script]] ..]]
open_project [file join $repo_dir build RGB_LED_Color_Mixer.xpr]

set testbenches {pwm_gen_tb hue_to_rgb_tb lfsr_tb color_mixer_controller_tb}

foreach tb $testbenches {
  puts "=== Running $tb ==="
  set_property top $tb [get_filesets sim_1]
  set_property top_lib xil_defaultlib [get_filesets sim_1]
  launch_simulation -simset sim_1 -mode behavioral
  run all
  close_sim
}

close_project
