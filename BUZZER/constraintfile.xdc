## EDGE Artix 7 XC7A35T
## 50 MHz Clock
set_property PACKAGE_PIN N11 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 20.000 [get_ports clk]

## Built-in Buzzer
set_property PACKAGE_PIN K12 [get_ports buzzer]
set_property IOSTANDARD LVCMOS33 [get_ports buzzer]
