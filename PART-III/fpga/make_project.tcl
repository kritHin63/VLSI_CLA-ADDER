# Creates (and optionally builds) the Vivado project for the Boolean board.
#
# GUI : Vivado Tcl Console ->  cd D:/part3_verilog_krithin
#                              set argv {hw_simd_scope_top}; source make_project.tcl
# CMD : vivado -mode batch -source make_project.tcl -tclargs hw_simd_scope_top build
#
# 1st argument (top)  : hw_simd_scope_top | hw_cla4_scope_top | boolean_simd_demo | part3_sim
#                       part3_sim = simulation-only project with tb_cla4, tb_simd8 and the exhaustive tests
# 2nd argument (opt.) : build  -> also runs synthesis, implementation and bitstream

set top   [lindex $argv 0]
set build [expr {[llength $argv] > 1 && [lindex $argv 1] eq "build"}]
if {$top eq ""} { set top hw_simd_scope_top }

set src  [file normalize [file dirname [info script]]]
set part xc7s50csga324-1

switch $top {
    hw_simd_scope_top { set rtl {hw_simd_scope_top.v simd_adder8_regce.v simd_adder8.v cla4.v}
                        set xdc hw_scope_boolean.xdc ; set tb tb_hw_simd.v }
    hw_cla4_scope_top { set rtl {hw_cla4_scope_top.v cla4_regce.v cla4.v}
                        set xdc hw_scope_boolean.xdc ; set tb tb_hw_cla4.v }
    boolean_simd_demo { set rtl {boolean_simd_demo.v simd_adder8.v cla4.v}
                        set xdc boolean_simd_demo.xdc ; set tb "" }
    part3_sim         { set rtl {simd_adder8_reg.v cla4_reg.v simd_adder8.v cla4.v}
                        set xdc "" ; set tb {tb_cla4.v tb_simd8.v tb_cla4_exh.v tb_simd8_exh.v}
                        set top_rtl simd_adder8_reg }
    default { error "unknown top '$top'" }
}

create_project $top $src/vivado/$top -part $part -force

foreach f $rtl { add_files -norecurse $src/$f }
if {$xdc ne ""} { add_files -fileset constrs_1 -norecurse $src/$xdc }
if {[info exists top_rtl]} { set_property top $top_rtl [current_fileset] } else { set_property top $top [current_fileset] }

if {$tb ne ""} {
    foreach f $tb { add_files -fileset sim_1 -norecurse $src/$f }
    set_property top [file rootname [lindex $tb 0]] [get_filesets sim_1]
    set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
}
update_compile_order -fileset sources_1

if {$build} {
    launch_runs impl_1 -to_step write_bitstream -jobs 4
    wait_on_run impl_1
    open_run impl_1
    report_timing_summary -file $src/vivado/$top/timing_summary.txt
    report_utilization    -file $src/vivado/$top/utilization.txt
    puts "BITSTREAM: [glob -nocomplain $src/vivado/$top/$top.runs/impl_1/*.bit]"
}
