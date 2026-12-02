## Boolean board (Spartan-7 XC7S50-CSGA324-1) - constraints for
##   hw_simd_scope_top.v   and   hw_cla4_scope_top.v   (same port list, use this one file for either top)
## Pins taken from the course slides "Boolean Board and Vivado" (slide 6 board silkscreen, slide 8 Pmod map, slide 9 clock).
##
## Pmod numbering (every Pmod): pins 1-4 and 7-10 = signals, 5 and 11 = GND, 6 and 12 = 3.3 V.
## Pin 1 is the square pad on the board.  PX[0..3] -> Pmod pins 1..4,  PX[4..7] -> Pmod pins 7..10.
##   PC -> PmodA (lower-left header)   PB -> PmodB (upper-left header)   PA -> PmodC (upper-right header)
##   (PA and PC are swapped so the delay-test signals Cin/Cout8/Cout4 come out on PmodA)

## ---------------------------------------------------------------- 100 MHz clock
set_property -dict {PACKAGE_PIN F14 IOSTANDARD LVCMOS33} [get_ports clk100]
create_clock -period 10.000 -name sys_clk [get_ports clk100]

## ---------------------------------------------------------------- slide switches
set_property -dict {PACKAGE_PIN V2 IOSTANDARD LVCMOS33} [get_ports {SW[0]}]
set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS33} [get_ports {SW[1]}]
set_property -dict {PACKAGE_PIN U1 IOSTANDARD LVCMOS33} [get_ports {SW[2]}]
set_property -dict {PACKAGE_PIN T2 IOSTANDARD LVCMOS33} [get_ports {SW[3]}]
set_property -dict {PACKAGE_PIN T1 IOSTANDARD LVCMOS33} [get_ports {SW[4]}]
set_property -dict {PACKAGE_PIN R2 IOSTANDARD LVCMOS33} [get_ports {SW[5]}]
set_property -dict {PACKAGE_PIN R1 IOSTANDARD LVCMOS33} [get_ports {SW[6]}]
set_property -dict {PACKAGE_PIN P2 IOSTANDARD LVCMOS33} [get_ports {SW[7]}]
set_property -dict {PACKAGE_PIN P1 IOSTANDARD LVCMOS33} [get_ports {SW[8]}]
set_property -dict {PACKAGE_PIN N2 IOSTANDARD LVCMOS33} [get_ports {SW[9]}]
set_property -dict {PACKAGE_PIN N1 IOSTANDARD LVCMOS33} [get_ports {SW[10]}]
set_property -dict {PACKAGE_PIN M2 IOSTANDARD LVCMOS33} [get_ports {SW[11]}]
set_property -dict {PACKAGE_PIN M1 IOSTANDARD LVCMOS33} [get_ports {SW[12]}]
set_property -dict {PACKAGE_PIN L1 IOSTANDARD LVCMOS33} [get_ports {SW[13]}]
set_property -dict {PACKAGE_PIN K2 IOSTANDARD LVCMOS33} [get_ports {SW[14]}]
set_property -dict {PACKAGE_PIN K1 IOSTANDARD LVCMOS33} [get_ports {SW[15]}]

## ---------------------------------------------------------------- push buttons (BTN[0] = reset)
set_property -dict {PACKAGE_PIN J2 IOSTANDARD LVCMOS33} [get_ports {BTN[0]}]
set_property -dict {PACKAGE_PIN J5 IOSTANDARD LVCMOS33} [get_ports {BTN[1]}]
set_property -dict {PACKAGE_PIN H2 IOSTANDARD LVCMOS33} [get_ports {BTN[2]}]
set_property -dict {PACKAGE_PIN J1 IOSTANDARD LVCMOS33} [get_ports {BTN[3]}]

## ---------------------------------------------------------------- LEDs
set_property -dict {PACKAGE_PIN G1 IOSTANDARD LVCMOS33} [get_ports {LED[0]}]
set_property -dict {PACKAGE_PIN G2 IOSTANDARD LVCMOS33} [get_ports {LED[1]}]
set_property -dict {PACKAGE_PIN F1 IOSTANDARD LVCMOS33} [get_ports {LED[2]}]
set_property -dict {PACKAGE_PIN F2 IOSTANDARD LVCMOS33} [get_ports {LED[3]}]
set_property -dict {PACKAGE_PIN E1 IOSTANDARD LVCMOS33} [get_ports {LED[4]}]
set_property -dict {PACKAGE_PIN E2 IOSTANDARD LVCMOS33} [get_ports {LED[5]}]
set_property -dict {PACKAGE_PIN E3 IOSTANDARD LVCMOS33} [get_ports {LED[6]}]
set_property -dict {PACKAGE_PIN E5 IOSTANDARD LVCMOS33} [get_ports {LED[7]}]
set_property -dict {PACKAGE_PIN E6 IOSTANDARD LVCMOS33} [get_ports {LED[8]}]
set_property -dict {PACKAGE_PIN C3 IOSTANDARD LVCMOS33} [get_ports {LED[9]}]
set_property -dict {PACKAGE_PIN B2 IOSTANDARD LVCMOS33} [get_ports {LED[10]}]
set_property -dict {PACKAGE_PIN A2 IOSTANDARD LVCMOS33} [get_ports {LED[11]}]
set_property -dict {PACKAGE_PIN B3 IOSTANDARD LVCMOS33} [get_ports {LED[12]}]
set_property -dict {PACKAGE_PIN A3 IOSTANDARD LVCMOS33} [get_ports {LED[13]}]
set_property -dict {PACKAGE_PIN B4 IOSTANDARD LVCMOS33} [get_ports {LED[14]}]
set_property -dict {PACKAGE_PIN A4 IOSTANDARD LVCMOS33} [get_ports {LED[15]}]

## ---------------------------------------------------------------- PmodA  -> PC[7:0]  (delay-test signals, swapped onto PmodA)
set_property -dict {PACKAGE_PIN B13 IOSTANDARD LVCMOS33} [get_ports {PC[0]}]   ;# JA pin 1
set_property -dict {PACKAGE_PIN A13 IOSTANDARD LVCMOS33} [get_ports {PC[1]}]   ;# JA pin 2
set_property -dict {PACKAGE_PIN B14 IOSTANDARD LVCMOS33} [get_ports {PC[2]}]   ;# JA pin 3
set_property -dict {PACKAGE_PIN A14 IOSTANDARD LVCMOS33} [get_ports {PC[3]}]   ;# JA pin 4
set_property -dict {PACKAGE_PIN E12 IOSTANDARD LVCMOS33} [get_ports {PC[4]}]   ;# JA pin 7
set_property -dict {PACKAGE_PIN D12 IOSTANDARD LVCMOS33} [get_ports {PC[5]}]   ;# JA pin 8
set_property -dict {PACKAGE_PIN C13 IOSTANDARD LVCMOS33} [get_ports {PC[6]}]   ;# JA pin 9
set_property -dict {PACKAGE_PIN C14 IOSTANDARD LVCMOS33} [get_ports {PC[7]}]   ;# JA pin 10

## ---------------------------------------------------------------- PmodB  -> PB[7:0]
set_property -dict {PACKAGE_PIN B15 IOSTANDARD LVCMOS33} [get_ports {PB[0]}]   ;# JB pin 1
set_property -dict {PACKAGE_PIN A15 IOSTANDARD LVCMOS33} [get_ports {PB[1]}]   ;# JB pin 2
set_property -dict {PACKAGE_PIN B16 IOSTANDARD LVCMOS33} [get_ports {PB[2]}]   ;# JB pin 3
set_property -dict {PACKAGE_PIN A16 IOSTANDARD LVCMOS33} [get_ports {PB[3]}]   ;# JB pin 4
set_property -dict {PACKAGE_PIN B17 IOSTANDARD LVCMOS33} [get_ports {PB[4]}]   ;# JB pin 7
set_property -dict {PACKAGE_PIN A17 IOSTANDARD LVCMOS33} [get_ports {PB[5]}]   ;# JB pin 8
set_property -dict {PACKAGE_PIN C17 IOSTANDARD LVCMOS33} [get_ports {PB[6]}]   ;# JB pin 9
set_property -dict {PACKAGE_PIN B18 IOSTANDARD LVCMOS33} [get_ports {PB[7]}]   ;# JB pin 10

## ---------------------------------------------------------------- PmodC  -> PA[7:0]  (self-test signals, swapped onto PmodC)
set_property -dict {PACKAGE_PIN T6 IOSTANDARD LVCMOS33} [get_ports {PA[0]}]    ;# JC pin 1
set_property -dict {PACKAGE_PIN T5 IOSTANDARD LVCMOS33} [get_ports {PA[1]}]    ;# JC pin 2
set_property -dict {PACKAGE_PIN R5 IOSTANDARD LVCMOS33} [get_ports {PA[2]}]    ;# JC pin 3
set_property -dict {PACKAGE_PIN T4 IOSTANDARD LVCMOS33} [get_ports {PA[3]}]    ;# JC pin 4
set_property -dict {PACKAGE_PIN R7 IOSTANDARD LVCMOS33} [get_ports {PA[4]}]    ;# JC pin 7
set_property -dict {PACKAGE_PIN R6 IOSTANDARD LVCMOS33} [get_ports {PA[5]}]    ;# JC pin 8
set_property -dict {PACKAGE_PIN P6 IOSTANDARD LVCMOS33} [get_ports {PA[6]}]    ;# JC pin 9
set_property -dict {PACKAGE_PIN P5 IOSTANDARD LVCMOS33} [get_ports {PA[7]}]    ;# JC pin 10

## ---------------------------------------------------------------- timing
## Switches/buttons are slow and asynchronous; LED and scope outputs are observed, not timed.
set_false_path -from [get_ports {SW[*] BTN[*]}]
set_false_path -to   [get_ports {LED[*] PA[*] PB[*] PC[*]}]

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
