#!/bin/bash

echo ""
echo "================================"
echo "Running Verilator Lint"
echo "================================"
echo ""

cd "$(dirname "$0")/../.." || exit 1

# single_cycled_top.v is a separate top, so it is not linted here
verilator --lint-only -Wall --top-module pipelined_top \
sim/lint_waivers.vlt \
$(ls rtl/core/*.v | grep -v single_cycled_top.v) \
rtl/pipeline/hazard/*.v \
rtl/pipeline/registers/*.v \
rtl/pipeline/stages/*.v \
rtl/pipeline/*.v

if [ $? -ne 0 ]; then
    echo ""
    echo "Lint failed."
    exit 1
fi

echo "Lint clean."
echo ""
