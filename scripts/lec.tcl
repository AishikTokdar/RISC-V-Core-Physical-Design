read library -both -liberty libs/sky130_fd_sc_hd__tt_025C_1v80.lib

read design rtl/picorv32.v -golden -verilog

read design 1.Genus/4.Synthesized_Netlist/synthesized_netlist.v -revised -verilog

set root module picorv32_main -both
set system mode lec
add compared points -all
compare

report verification > 2.LEC/lec_verification_report.txt
exit
