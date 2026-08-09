## =============================================================================
## traffic_light_constraints.xdc
##
## Template pin constraints for traffic_light_controller, written against the
## Digilent Basys3 (Xilinx Artix-7, XC7A35T) pinout, which is the board most
## Vivado tutorials/courses use in place of an older Spartan-6 kit. If you are
## targeting a different board (e.g. Digilent Cmod S7 / Spartan-7, or a
## Nexys board), replace the PACKAGE_PIN values with your board's own
## User Constraints Guide / master XDC — the port names on the left do not
## need to change.
## =============================================================================

## ---- 100 MHz system clock ----
set_property PACKAGE_PIN W5   [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## ---- Reset (center pushbutton, btnC) ----
set_property PACKAGE_PIN U18  [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]

## ---- Emergency vehicle sensor inputs (slide switches SW0 / SW1) ----
## In a real deployment these would come from an RF/IR receiver or
## V2X radio module instead of a switch.
set_property PACKAGE_PIN V17  [get_ports ev_ns]
set_property IOSTANDARD LVCMOS33 [get_ports ev_ns]
set_property PACKAGE_PIN V16  [get_ports ev_ew]
set_property IOSTANDARD LVCMOS33 [get_ports ev_ew]

## ---- North-South light outputs (LEDs) ----
set_property PACKAGE_PIN U16  [get_ports ns_red]
set_property IOSTANDARD LVCMOS33 [get_ports ns_red]
set_property PACKAGE_PIN E19  [get_ports ns_yellow]
set_property IOSTANDARD LVCMOS33 [get_ports ns_yellow]
set_property PACKAGE_PIN U19  [get_ports ns_green]
set_property IOSTANDARD LVCMOS33 [get_ports ns_green]

## ---- East-West light outputs (LEDs) ----
set_property PACKAGE_PIN V19  [get_ports ew_red]
set_property IOSTANDARD LVCMOS33 [get_ports ew_red]
set_property PACKAGE_PIN W18  [get_ports ew_yellow]
set_property IOSTANDARD LVCMOS33 [get_ports ew_yellow]
set_property PACKAGE_PIN U15  [get_ports ew_green]
set_property IOSTANDARD LVCMOS33 [get_ports ew_green]

## ---- Emergency-active status LED ----
set_property PACKAGE_PIN V14  [get_ports emergency_active]
set_property IOSTANDARD LVCMOS33 [get_ports emergency_active]

## ---- Configuration options (typical for 7-series) ----
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
