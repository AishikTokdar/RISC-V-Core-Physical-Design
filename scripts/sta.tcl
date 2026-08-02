source [file join $::env(FLOW_ROOT) config sta_setup.tcl]
read_verilog 3.Innovus/picorv32_postroute.v
set_top_module picorv32_main
read_sdc 3.Innovus/picorv32_postroute.sdc
read_spef 3.Innovus/picorv32_postroute.spef

report_timing -late -max_paths 10 > 6.Tempus/setup.rpt
report_timing -early -max_paths 10 > 6.Tempus/hold.rpt
report_analysis_coverage > 6.Tempus/coverage.rpt

report_clocks > 6.Tempus/clocks.rpt
report_constraints -all > 6.Tempus/constraints.rpt

puts "STA reports generated."
exit
