set init_pwr_net {VDD}
set init_gnd_net {VSS}
set init_verilog {1.Genus/4.Synthesized_Netlist/synthesized_netlist.v}
set init_top_cell {picorv32_main}
set init_lef_file {sky130_fd_sc_hd.lef}
# The lab setup supplies technology LEFs, timing views, and extraction inputs.
source [file join $::env(FLOW_ROOT) config pnr_setup.tcl]
init_design

floorplan -site unithd -r 0.7 0.6 10.0 10.0 10.0 10.0

addRing -type outer -nets {VDD VSS} -width 2.0 -spacing 0.5 -layer {met4 met5}
sroute -connect {blockPin padPin corePin}

place_opt_design

create_clock_tree_spec
ccopt_design

routeDesign
optDesign -postRoute

write_db 3.Innovus/picorv32_postroute.db
write_netlist 3.Innovus/picorv32_postroute.v
write_sdc 3.Innovus/picorv32_postroute.sdc
write_spef 3.Innovus/picorv32_postroute.spef

puts "PnR Flow Finished Successfully."
exit
