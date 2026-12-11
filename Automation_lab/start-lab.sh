#!/usr/bin/env bash
set -euo pipefail

printf 'Local health-check endpoints:\n'
printf '  Fast:  http://health-target:8080/fast\n'
printf '  Slow:  http://health-target:8080/slow (expected timeout at 2 seconds)\n'
printf '  API:   http://health-target:8080/health\n'
printf 'Database: %s/automation_lab/data/health.db\n\n' "${HOME:?HOME must be set}"
exec bash -l
