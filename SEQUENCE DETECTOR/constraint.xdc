
## EDGE Artix-7
## FPGA: XC7A35TFTG256-1

## ============================================
## 50 MHz CLOCK
## ============================================

set_property PACKAGE_PIN N11 [get_ports {clk}]
set_property IOSTANDARD LVCMOS33 [get_ports {clk}]

create_clock -period 20.000 -name sys_clk [get_ports {clk}]


## ============================================
## FOUR INPUT SWITCHES
## ============================================

## sw[3] = SW6
## sw[2] = SW5
## sw[1] = SW4
## sw[0] = SW3

set_property PACKAGE_PIN M2 [get_ports {sw[3]}]
set_property PACKAGE_PIN M4 [get_ports {sw[2]}]
set_property PACKAGE_PIN L4 [get_ports {sw[1]}]
set_property PACKAGE_PIN L5 [get_ports {sw[0]}]

set_property IOSTANDARD LVCMOS33 [get_ports {sw[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {sw[0]}]


## ============================================
## RESET PUSH BUTTON
## Active HIGH
## ============================================

set_property PACKAGE_PIN M14 [get_ports {reset}]
set_property IOSTANDARD LVCMOS33 [get_ports {reset}]
set_property PULLDOWN true [get_ports {reset}]


## ============================================
## FOUR LED OUTPUTS
## ============================================

set_property PACKAGE_PIN K1 [get_ports {led[3]}]
set_property PACKAGE_PIN J1 [get_ports {led[2]}]
set_property PACKAGE_PIN H3 [get_ports {led[1]}]
set_property PACKAGE_PIN J3 [get_ports {led[0]}]

set_property IOSTANDARD LVCMOS33 [get_ports {led[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[0]}]


## ============================================
## BUZZER
## ============================================

set_property PACKAGE_PIN K12 [get_ports {buzzer}]
set_property IOSTANDARD LVCMOS33 [get_ports {buzzer}]
