# EDGE Artix-7
# Sensor project constraints

# Configuration voltage
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

# -----------------------------------
# 1. Clock - 50 MHz
# -----------------------------------
set_property -dict {PACKAGE_PIN N11 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name sys_clk -period 20.000 [get_ports clk]

# -----------------------------------
# 2. Reset button
# -----------------------------------
set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports rst]

# -----------------------------------
# 3. Ultrasonic sensor
# -----------------------------------
# J11 pin 5 - TRIG
set_property -dict {PACKAGE_PIN M16 IOSTANDARD LVCMOS33} [get_ports trig]

# J11 pin 6 - ECHO
set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports echo]

# -----------------------------------
# 4. PIR sensor
# -----------------------------------
# J11 pin 7 - PIR OUT
set_property -dict {PACKAGE_PIN P15 IOSTANDARD LVCMOS33} [get_ports pir_out]

# -----------------------------------
# 5. Onboard LEDs
# -----------------------------------
# D3 - Ultrasonic detection
set_property -dict {PACKAGE_PIN J3 IOSTANDARD LVCMOS33} [get_ports led_object]

# D4 - PIR motion detection
set_property -dict {PACKAGE_PIN H3 IOSTANDARD LVCMOS33} [get_ports led_motion]

# D5 - Normal condition
set_property -dict {PACKAGE_PIN J1 IOSTANDARD LVCMOS33} [get_ports led_normal]

# -----------------------------------
# 6. Onboard buzzer
# -----------------------------------
set_property -dict {PACKAGE_PIN K12 IOSTANDARD LVCMOS33} [get_ports buzzer]
