#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${HOME:-}" || "$HOME" == "/" ]]; then
  printf 'Refusing to initialize: HOME must be a non-root home directory.\n' >&2
  exit 1
fi

lab_dir="$HOME/automation_lab"
if [[ -e "$lab_dir" ]]; then
  printf 'Refusing to overwrite %s. Remove it first if you want a fresh attempt.\n' "$lab_dir" >&2
  exit 1
fi

mkdir -p "$lab_dir/data"
python3 - "$lab_dir/data/health.db" <<'PY'
import sqlite3
import sys

with sqlite3.connect(sys.argv[1]) as connection:
    connection.execute(
        "CREATE TABLE component_status "
        "(component TEXT PRIMARY KEY, status TEXT NOT NULL)"
    )
    connection.executemany(
        "INSERT INTO component_status (component, status) VALUES (?, ?)",
        [("api", "ready"), ("database", "ready")],
    )
PY

printf 'Exercise initialized at %s\n' "$lab_dir"
