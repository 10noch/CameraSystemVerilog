set_property -dict { PACKAGE_PIN F14 IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -period 10.000 -name sys_clk [get_ports clk]

set_property -dict { PACKAGE_PIN TODO IOSTANDARD LVCMOS33 } [get_ports csync]
set_property -dict { PACKAGE_PIN TODO IOSTANDARD LVCMOS33 } [get_ports cvsync]
set_property -dict { PACKAGE_PIN TODO IOSTANDARD LVCMOS33 } [get_ports oddeven]

set_property -dict { PACKAGE_PIN TODO IOSTANDARD LVCMOS33 } [get_ports {sw[0]}]
set_property -dict { PACKAGE_PIN TODO IOSTANDARD LVCMOS33 } [get_ports {sw[1]}]

set_property -dict { PACKAGE_PIN B13 IOSTANDARD LVCMOS33 } [get_ports vauxp0]
set_property -dict { PACKAGE_PIN A13 IOSTANDARD LVCMOS33 } [get_ports vauxn0]

set_false_path -from [get_ports csync]
set_false_path -from [get_ports cvsync]
set_false_path -from [get_ports oddeven]
set_false_path -from [get_ports {sw[*]}]