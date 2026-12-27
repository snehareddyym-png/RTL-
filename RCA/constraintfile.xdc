## four_bit_adder on the EDGE Artix 7 (XC7A35T)

## Slide switches
set_property PACKAGE_PIN M2  [get_ports {a[3]}];   # SW6
set_property PACKAGE_PIN M4  [get_ports {a[2]}];   # SW5
set_property PACKAGE_PIN L4  [get_ports {a[1]}];   # SW4
set_property PACKAGE_PIN L5  [get_ports {a[0]}];   # SW3
set_property PACKAGE_PIN N1  [get_ports {b[3]}];   # SW10
set_property PACKAGE_PIN N2  [get_ports {b[2]}];   # SW9
set_property PACKAGE_PIN N3  [get_ports {b[1]}];   # SW8
set_property PACKAGE_PIN M1  [get_ports {b[0]}];   # SW7

## Push buttons
set_property PACKAGE_PIN M14 [get_ports {cin}];    # SW22 (centre)

## LEDs
set_property PACKAGE_PIN K1  [get_ports {sum[3]}]; # D6
set_property PACKAGE_PIN J1  [get_ports {sum[2]}]; # D5
set_property PACKAGE_PIN H3  [get_ports {sum[1]}]; # D4
set_property PACKAGE_PIN J3  [get_ports {sum[0]}]; # D3
set_property PACKAGE_PIN L3  [get_ports {cout}];   # D8

## All the pins above are 3.3 V I/O
set_property IOSTANDARD LVCMOS33 [get_ports {a[*] b[*] cin sum[*] cout}]
