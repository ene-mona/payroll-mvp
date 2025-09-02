#!/usr/bin/env bash
set -e
pids=()

run() { echo "→ $1"; ./gradlew "$1" & pids+=($!); }

run :services:gateway:bootRun
run :services:org-service:bootRun
run :services:employee-service:bootRun
run :services:payroll-service:bootRun
run :services:payment-service:bootRun
run :services:reporting-service:bootRun

trap 'echo; echo "Stopping..."; kill ${pids[@]} 2>/dev/null; wait' INT TERM
echo "All services starting. Press Ctrl+C to stop."
wait
