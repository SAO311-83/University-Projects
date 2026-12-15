#!/usr/bin/env bash
set -euo pipefail

check_results() {
    if grep -q "<failure" results.xml; then
        echo "Cocotb regression failed; see results.xml" >&2
        exit 1
    fi
}

run_full_system() {
    local variant="$1"
    local name="$2"
    make \
        CORE_VARIANT="$variant" \
        SIM_BUILD="sim_build_regression_${name}"
    check_results
}

run_unit() {
    local makefile="$1"
    local build="$2"
    make -f "$makefile" SIM_BUILD="$build" WAVES=1
    check_results
}

run_full_system 0 bit_parallel
run_full_system 1 bit_serial
run_full_system 2 zero_skip

run_unit Makefile.bitserial-unit sim_build_bitserial_unit
run_unit Makefile.zeroskip-unit sim_build_zeroskip_unit

for variant in 0 1 2; do
    make \
        MODULE=test_latency \
        CORE_VARIANT="$variant" \
        SIM_BUILD="sim_build_benchmark_${variant}"
    check_results
done

echo "All accelerator variants, unit tests, and benchmarks passed."
