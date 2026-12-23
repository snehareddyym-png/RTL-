
## =========================================
## EDGE ARTIX-7 FPGA
## XC7A35TFTG256-1
## Touch Controlled IR Obstacle Detection
## =========================================

## FPGA configuration voltage

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

## =========================================
## 50 MHz Clock
## =========================================

set_property -dict {PACKAGE_PIN N11 IOSTANDARD LVCMOS33} [get_ports clk]

create_clock -period 20.000 -name sys_clk [get_ports clk]

## =========================================
## Reset - SW22 (Centre Push Button)
## Active HIGH
## =========================================

set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33 PULLDOWN true} [get_ports reset]

## =========================================
## TTP223 Touch Sensor
## J11 Pin 5 = M16
## =========================================

set_property -dict {PACKAGE_PIN M16 IOSTANDARD LVCMOS33} [get_ports touch_in]

## =========================================
## FC-51 IR Sensor
## J11 Pin 6 = N16
## =========================================

set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports ir_out]

## =========================================
## Built-in LED D3
## =========================================

set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports led]

## =========================================
## Built-in Buzzer
## J12 jumper must be enabled
## =========================================

set_property -dict {PACKAGE_PIN K12 IOSTANDARD LVCMOS33} [get_ports Buzzer]

## =========================================
## END OF CONSTRAINT FILE
## =========================================
