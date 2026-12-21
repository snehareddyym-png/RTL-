<CodeBlock language="tcl" editable>
## ==========================================
## EDGE ARTIX-7 XC7A35TFTG256-1
## TEMPERATURE + ESP8266 WIFI
## ==========================================

FPGA CONFIGURATION
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
==========================================
50 MHz CLOCK
==========================================
set_property PACKAGE_PIN N11 [get_ports {clk}]
set_property IOSTANDARD LVCMOS33 [get_ports {clk}]

create_clock -period 20.000 -name sys_clk [get_ports {clk}]
==========================================
ONBOARD BUZZER
==========================================
set_property PACKAGE_PIN K12 [get_ports {buzzer}]
set_property IOSTANDARD LVCMOS33 [get_ports {buzzer}]
==========================================
ONBOARD LM35 - VAUX7
==========================================
set_property PACKAGE_PIN C1 [get_ports {vauxp7}]
set_property PACKAGE_PIN B1 [get_ports {vauxn7}]
Analog XADC inputs:
Do not assign LVCMOS18 or LVCMOS33.
==========================================
ESP8266 TRANSMIT
==========================================
set_property PACKAGE_PIN J15 [get_ports {wifi_txd}]
set_property IOSTANDARD LVCMOS33 [get_ports {wifi_txd}]
==========================================
END OF CONSTRAINTS
==========================================
</CodeBlock>
