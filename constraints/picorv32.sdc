create_clock -name clk -period 10.0 [get_ports clk]

set_clock_uncertainty 0.2 [get_clocks clk]

set_input_delay -clock clk 4.0 [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay -clock clk 4.0 [all_outputs]

set_max_transition 0.5 [current_design]
set_max_fanout 20 [current_design]
