#!/bin/bash

echo ""
echo "================================"
echo "Running FPGA Port Test"
echo "================================"
echo ""

cd "$(dirname "$0")/../.." || exit 1

mkdir -p sim/build
mkdir -p sim/waveforms

iverilog -Wall -o sim/build/fpga_ports.vvp \
rtl/core/*.v \
rtl/pipeline/hazard/*.v \
rtl/pipeline/registers/*.v \
rtl/pipeline/stages/*.v \
rtl/pipeline/*.v \
tb/programs/fpga_ports_tb.v

if [ $? -ne 0 ]; then
    echo ""
    echo "Compilation failed."
    exit 1
fi

vvp sim/build/fpga_ports.vvp

echo ""
echo "FPGA port simulation completed."
echo ""
