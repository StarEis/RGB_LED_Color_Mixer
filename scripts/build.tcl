# Rebuilds the RGB LED Color Mixer project from a clean checkout and generates the bitstream and reports.
# Usage (from the repository root):
#   vivado -mode batch -source scripts/build.tcl

set repo_dir  [file normalize [file join [file dirname [info script]] ..]]
set proj_name RGB_LED_Color_Mixer
set proj_dir  [file join $repo_dir build]
set bd_name   Color_mixer_top

create_project $proj_name $proj_dir -part xc7z020clg400-1 -force
set_property board_part digilentinc.com:zybo-z7-20:part0:1.2 [current_project]
set_property target_language Verilog [current_project]

# Sources, constraints and testbenches
add_files -norecurse [glob [file join $repo_dir rtl *.v]]
add_files -fileset constrs_1 -norecurse [file join $repo_dir constraints RGB_LED_Color_Mixer.xdc]
add_files -fileset sim_1 -norecurse [glob [file join $repo_dir sim *.v]]
update_compile_order -fileset sources_1

# Block design: prefer the script exported with write_bd_tcl, fall back to the saved .bd file
set bd_tcl [file join $repo_dir scripts ${bd_name}_bd.tcl]
if {[file exists $bd_tcl]} {
  source $bd_tcl
} else {
  import_files -norecurse [file join $repo_dir ip $bd_name ${bd_name}.bd]
}
set bd_file [get_files ${bd_name}.bd]
generate_target all $bd_file
make_wrapper -files $bd_file -top -import
set_property top ${bd_name}_wrapper [current_fileset]
update_compile_order -fileset sources_1

# Implementation and bitstream
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
  error "Implementation failed"
}

# Reports
set results_dir [file join $repo_dir results]
file mkdir $results_dir
open_run impl_1
report_timing_summary -report_unconstrained -file [file join $results_dir timing_summary.rpt]
report_utilization -file [file join $results_dir utilization.rpt]
report_cdc -file [file join $results_dir cdc.rpt]
report_drc -file [file join $results_dir drc.rpt]
report_methodology -file [file join $results_dir methodology.rpt]

file copy -force [file join $proj_dir ${proj_name}.runs impl_1 ${bd_name}_wrapper.bit] \
  [file join $results_dir ${proj_name}.bit]
puts "Build finished: results/${proj_name}.bit"
