# Out-of-context synthesis and implementation of the RV32I core (no AXI, no pins).
# Save as fpga/ooc_timing.tcl in the repo. Run it from a folder OUTSIDE the repo:
# checkpoints go to vivado_build/ in the current folder, so the repo stays clean.
# In the Vivado Tcl Console:
#
#   cd C:/path/to/vivado_work
#   source C:/path/to/repo/fpga/ooc_timing.tcl
#   run_ooc 10                                 ;# one run, 10 ns clock (100 MHz)
#   foreach p {9.0 8.5 8.0} { run_ooc $p }     ;# sweep
#
# Reports:     <repo>/docs/fpga/core_ooc/<period>ns/   (commit these)
# Checkpoints: <current folder>/vivado_build/
#
# Synthesis always aims at synth_period (default 8 ns), so every run in a sweep
# places and routes the same netlist. Only the implementation clock changes.
# To use another target:  run_ooc 10 7.5
#
# Every run adds one row to <repo>/docs/fpga/core_ooc/summary.csv

set ooc_root [file dirname [file dirname [file normalize [info script]]]]

# Read one "Used" value out of the text of report_utilization
proc ooc_used {report row} {
    if {[regexp "\\|\\s*$row\\*?\\s*\\|\\s*(\\d+)" $report -> used]} { return $used }
    return "?"
}

proc run_ooc {period {synth_period 8.0}} {
    global ooc_root
    set period [format %.2f $period]
    set part   xc7z020clg400-1
    set top    pipelined_top
    set out    $ooc_root/docs/fpga/core_ooc/${period}ns
    set build  [pwd]/vivado_build
    file mkdir $out $build

    # Start clean. This closes whatever project or design is open.
    catch {close_project}
    create_project -in_memory -part $part

    read_verilog [concat \
        [glob $ooc_root/rtl/core/*.v] \
        [glob $ooc_root/rtl/pipeline/*.v] \
        [glob $ooc_root/rtl/pipeline/*/*.v]]

    # Constraints. Synthesis sees the tight clock, see the top of this file.
    set xdc $build/core_ooc.xdc
    set f [open $xdc w]
    puts $f "create_clock -name clk -period $synth_period \[get_ports clk\]"
    # Pretend a global clock buffer drives clk, as it will in the full design
    puts $f "set_property HD.CLK_SRC BUFGCTRL_X0Y16 \[get_ports clk\]"
    # rst is asynchronous and goes through reset_sync.v
    puts $f "set_false_path -from \[get_ports rst\]"
    close $f
    read_xdc $xdc

    synth_design -top $top -part $part -mode out_of_context
    report_timing_summary -file $out/post_synth_timing.rpt

    # Same clock name on the same port, so this replaces the synthesis clock
    create_clock -name clk -period $period [get_ports clk]

    opt_design      -directive Explore
    place_design    -directive Explore
    phys_opt_design -directive Explore
    route_design    -directive Explore

    # One more pass on the routed design, only if setup still fails
    if {[get_property SLACK [lindex [get_timing_paths -setup -max_paths 1] 0]] < 0} {
        phys_opt_design -directive Explore
    }
    write_checkpoint -force $build/core_${period}ns.dcp

    report_timing_summary -max_paths 10 -file $out/timing_summary.rpt
    report_timing -setup -max_paths 10 -nworst 1 -input_pins -file $out/worst_setup.rpt
    report_timing -hold -max_paths 5 -nworst 1 -file $out/worst_hold.rpt
    report_utilization -file $out/util.rpt
    report_utilization -hierarchical -file $out/util_hier.rpt
    report_power -file $out/power.rpt
    report_design_analysis -logic_level_distribution -file $out/logic_levels.rpt
    report_methodology -file $out/methodology.rpt
    report_route_status -file $out/route_status.rpt

    # Catch a clock that was not replaced, which would make every number wrong
    set actual [get_property PERIOD [get_clocks clk]]
    if {[llength [get_clocks]] != 1 || abs($actual - $period) > 0.001} {
        error "clk should be the only clock, at $period ns, but its period is $actual ns"
    }

    set path [lindex [get_timing_paths -setup -max_paths 1] 0]
    set wns  [get_property SLACK $path]
    set whs  [get_property SLACK [lindex [get_timing_paths -hold -max_paths 1] 0]]
    set fmax [format %.1f [expr {1000.0 / ($period - $wns)}]]
    set met  [expr {$wns >= 0 && $whs >= 0 ? "yes" : "NO"}]

    set util  [report_utilization -return_string]
    set luts  [ooc_used $util "Slice LUTs"]
    set lmem  [ooc_used $util "LUT as Memory"]
    set ffs   [ooc_used $util "Slice Registers"]

    set csv $ooc_root/docs/fpga/core_ooc/summary.csv
    set new [expr {![file exists $csv]}]
    set f [open $csv a]
    if {$new} { puts $f "period_ns,met,wns_ns,whs_ns,fmax_mhz,luts,lut_as_memory,ffs,levels,from,to" }
    puts $f [join [list $period $met $wns $whs $fmax $luts $lmem $ffs \
        [get_property LOGIC_LEVELS $path] \
        [get_property STARTPOINT_PIN $path] [get_property ENDPOINT_PIN $path]] ,]
    close $f

    puts "=============================================================="
    puts "Period $period ns   timing met: $met"
    puts "WNS $wns ns   WHS $whs ns   Fmax $fmax MHz"
    puts "LUTs $luts (as memory: $lmem)   FFs $ffs"
    puts "Worst path: [get_property STARTPOINT_PIN $path]"
    puts "        to: [get_property ENDPOINT_PIN $path]"
    puts "Reports: $out"
    puts "=============================================================="
}
