set_db init_lib_search_path {./libs}
set_db init_hdl_search_path {./rtl}
set_db library {sky130_fd_sc_hd__tt_025C_1v80.lib}

read_hdl -language sv picorv32.v
elaborate picorv32_main

read_sdc constraints/picorv32.sdc

syn_generic
syn_map
syn_opt

write_hdl > 1.Genus/4.Synthesized_Netlist/synthesized_netlist.v
write_sdc > 1.Genus/5.Output_SDC/picorv32_out.sdc

report area > 1.Genus/2.Reports/area.rpt
report power > 1.Genus/2.Reports/power.rpt
report timing > 1.Genus/2.Reports/timing.rpt
report qor > 1.Genus/2.Reports/report_qor.rpt

puts "Synthesis Finished Successfully."
exit
