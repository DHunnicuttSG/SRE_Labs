#!/usr/bin/env bash
set -uo pipefail

lab_dir="${HOME:?HOME must be set}/automation_lab"
script="$lab_dir/health_check.py"
report_dir="$lab_dir/reports"
report="$report_dir/health-check.txt"
score=0
total=100
script_succeeded=0

mkdir -p "$report_dir"
: > "$report"

check() {
  local points="$1"
  local label="$2"
  local pattern="$3"

  if (( script_succeeded == 1 )) && grep -Eiq -- "$pattern" "$report"; then
    printf '[PASS] %s (+%d)\n' "$label" "$points"
    score=$((score + points))
  else
    printf '[FAIL] %s (%d points)\n' "$label" "$points"
  fi
}

printf 'Running submitted health check...\n\n'
if [[ ! -f "$script" ]]; then
  printf '[FAIL] Create %s first.\n' "$script"
else
  if timeout 20s python3 "$script" >"$report" 2>&1; then
    script_succeeded=1
  else
    printf '[FAIL] Script exited unsuccessfully or exceeded 20 seconds. Output: %s\n' "$report"
  fi
fi

check 15 'disk utilization is reported' '^DISK: usage=[0-9]+([.][0-9]+)?% free=[0-9]+ bytes$'
check 15 'memory utilization is reported' '^MEMORY: usage=[0-9]+([.][0-9]+)?% available=[0-9]+ bytes$'
check 15 'fast URL returns HTTP 200 with latency' '^FAST_URL: PASS status=200 latency=[0-9]+([.][0-9]+)?s$'
check 20 'slow URL uses the expected 2-second timeout' '^SLOW_URL: PASS timed_out=true timeout=2s$'
check 15 'API health endpoint returns HTTP 200' '^API: PASS status=200$'
check 20 'database SELECT returns ready' '^DATABASE: PASS status=ready$'

printf '\nOutput saved to %s\n' "$report"
printf 'Score: %d/%d\n' "$score" "$total"
if (( score == total )); then
  printf 'Exercise complete.\n'
  exit 0
fi

printf 'Review the failed checks, make corrections, and run the grader again.\n'
exit 1
