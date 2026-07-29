read_verilog 3.Innovus/picorv32_postroute.v
link_design picorv32_main
read_sdc 3.Innovus/picorv32_postroute.sdc
read_spef 3.Innovus/picorv32_postroute.spef

report_timing -delay_type setup > 6.Tempus/setup.rpt
report_timing -delay_type hold > 6.Tempus/hold.rpt
report_analysis_coverage > 6.Tempus/timing.rpt

puts "STA Sign-off Finished Successfully."
exit
