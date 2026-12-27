
## =========================================
## EDGE ARTIX-7 PASSWORD DOOR SYSTEM
## =========================================

## 50 MHz clock
set_property -dict {PACKAGE_PIN N11 IOSTANDARD LVCMOS33} [get_ports {clk}]
create_clock -period 20.000 -name sys_clk_pin [get_ports {clk}]

## =========================================
## 16 SLIDE SWITCHES
## sw[0] is the rightmost switch
## sw[15] is the leftmost switch
## =========================================

set_property -dict {PACKAGE_PIN L5 IOSTANDARD LVCMOS33} [get_ports {sw[0]}]
set_property -dict {PACKAGE_PIN L4 IOSTANDARD LVCMOS33} [get_ports {sw[1]}]
set_property -dict {PACKAGE_PIN M4 IOSTANDARD LVCMOS33} [get_ports {sw[2]}]
set_property -dict {PACKAGE_PIN M2 IOSTANDARD LVCMOS33} [get_ports {sw[3]}]

set_property -dict {PACKAGE_PIN M1 IOSTANDARD LVCMOS33} [get_ports {sw[4]}]
set_property -dict {PACKAGE_PIN N3 IOSTANDARD LVCMOS33} [get_ports {sw[5]}]
set_property -dict {PACKAGE_PIN N2 IOSTANDARD LVCMOS33} [get_ports {sw[6]}]
set_property -dict {PACKAGE_PIN N1 IOSTANDARD LVCMOS33} [get_ports {sw[7]}]

set_property -dict {PACKAGE_PIN P1 IOSTANDARD LVCMOS33} [get_ports {sw[8]}]
set_property -dict {PACKAGE_PIN P4 IOSTANDARD LVCMOS33} [get_ports {sw[9]}]
set_property -dict {PACKAGE_PIN T8 IOSTANDARD LVCMOS33} [get_ports {sw[10]}]
set_property -dict {PACKAGE_PIN R8 IOSTANDARD LVCMOS33} [get_ports {sw[11]}]

set_property -dict {PACKAGE_PIN N6 IOSTANDARD LVCMOS33} [get_ports {sw[12]}]
set_property -dict {PACKAGE_PIN T7 IOSTANDARD LVCMOS33} [get_ports {sw[13]}]
set_property -dict {PACKAGE_PIN P8 IOSTANDARD LVCMOS33} [get_ports {sw[14]}]
set_property -dict {PACKAGE_PIN M6 IOSTANDARD LVCMOS33} [get_ports {sw[15]}]

## =========================================
## PUSH BUTTONS
## =========================================

## Top push button SW21 = Submit = pb[0]
set_property -dict {PACKAGE_PIN K13 IOSTANDARD LVCMOS33 PULLDOWN true} [get_ports {pb[0]}]

## Bottom push button SW23 = Reset = pb[1]
set_property -dict {PACKAGE_PIN L14 IOSTANDARD LVCMOS33 PULLDOWN true} [get_ports {pb[1]}]

## =========================================
## FOUR LEDs
## =========================================

## Door = led[0] = D3
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports {led[0]}]

## Window 1 = led[1] = D4
set_property -dict {PACKAGE_PIN H3 IOSTANDARD LVCMOS33} [get_ports {led[1]}]

## Window 2 = led[2] = D5
set_property -dict {PACKAGE_PIN J1 IOSTANDARD LVCMOS33} [get_ports {led[2]}]

## Window 3 = led[3] = D6
set_property -dict {PACKAGE_PIN K1 IOSTANDARD LVCMOS33} [get_ports {led[3]}]

## =========================================
## ONBOARD BUZZER
## =========================================

## Buzzer FPGA pin = K12
## Enable jumper J12 must be fitted

set_property -dict {PACKAGE_PIN K12 IOSTANDARD LVCMOS33} [get_ports {Buzzer}]

## =========================================
## FOUR-DIGIT SEVEN-SEGMENT DISPLAY
## =========================================

## Digit enable pins
## digit[0] = leftmost
## digit[3] = rightmost

set_property -dict {PACKAGE_PIN F2 IOSTANDARD LVCMOS33} [get_ports {digit[0]}]
set_property -dict {PACKAGE_PIN E1 IOSTANDARD LVCMOS33} [get_ports {digit[1]}]
set_property -dict {PACKAGE_PIN G5 IOSTANDARD LVCMOS33} [get_ports {digit[2]}]
set_property -dict {PACKAGE_PIN G4 IOSTANDARD LVCMOS33} [get_ports {digit[3]}]

## Seven-segment pins
## Seven_Seg[0] = A
## Seven_Seg[1] = B
## Seven_Seg[2] = C
## Seven_Seg[3] = D
## Seven_Seg[4] = E
## Seven_Seg[5] = F
## Seven_Seg[6] = G
## Seven_Seg[7] = DP

set_property -dict {PACKAGE_PIN G2 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[0]}]
set_property -dict {PACKAGE_PIN G1 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[1]}]
set_property -dict {PACKAGE_PIN H5 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[2]}]
set_property -dict {PACKAGE_PIN H4 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[3]}]
set_property -dict {PACKAGE_PIN J5 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[4]}]
set_property -dict {PACKAGE_PIN J4 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[5]}]
set_property -dict {PACKAGE_PIN H2 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[6]}]
set_property -dict {PACKAGE_PIN H1 IOSTANDARD LVCMOS33} [get_ports {Seven_Seg[7]}]

## =========================================
## FPGA CONFIGURATION
## =========================================

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
