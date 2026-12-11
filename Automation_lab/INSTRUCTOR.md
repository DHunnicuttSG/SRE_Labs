# Instructor Notes

## Learning objectives

Students practice Python standard-library automation: measuring filesystem and memory use, timing HTTP requests, enforcing a request timeout, checking an API health endpoint, and querying SQLite.

## Environment

The `health-target` Compose service provides:

- `/fast`: an immediate HTTP 200 response.
- `/slow`: a response delayed for 3.5 seconds, to exercise the student's 2-second timeout.
- `/health`: a JSON API health response with HTTP 200.

The student container contains a seeded SQLite database at `~/automation_lab/data/health.db`. Its `component_status` table includes a `database` row with status `ready`. The health target and database are local fixtures; no external requests are needed.

## Answer key

One valid implementation for `~/automation_lab/health_check.py` is:

```python
import json
import shutil
import sqlite3
import time
import urllib.error
import urllib.request
from contextlib import closing
from pathlib import Path


def memory_usage():
    values = {}
    with open("/proc/meminfo", encoding="ascii") as meminfo:
        for line in meminfo:
            key, value = line.split(":", 1)
            if key in {"MemTotal", "MemAvailable"}:
                values[key] = int(value.split()[0]) * 1024
    total = values["MemTotal"]
    available = values["MemAvailable"]
    return (100 * (total - available) / total, available)


disk = shutil.disk_usage("/")
disk_percent = 100 * (disk.total - disk.free) / disk.total
print(f"DISK: usage={disk_percent:.1f}% free={disk.free} bytes")

memory_percent, memory_available = memory_usage()
print(f"MEMORY: usage={memory_percent:.1f}% available={memory_available} bytes")

fast_url = "http://health-target:8080/fast"
started = time.perf_counter()
with urllib.request.urlopen(fast_url, timeout=2) as response:
    fast_status = response.status
elapsed = time.perf_counter() - started
print(f"FAST_URL: PASS status={fast_status} latency={elapsed:.3f}s")

slow_url = "http://health-target:8080/slow"
try:
    with urllib.request.urlopen(slow_url, timeout=2):
        raise RuntimeError("The slow endpoint unexpectedly responded before timeout")
except TimeoutError:
    pass
except urllib.error.URLError as error:
    if not isinstance(error.reason, TimeoutError):
        raise
print("SLOW_URL: PASS timed_out=true timeout=2s")

health_url = "http://health-target:8080/health"
with urllib.request.urlopen(health_url, timeout=2) as response:
    health_status = response.status
    health = json.load(response)
if health_status != 200 or health.get("status") != "ok":
    raise RuntimeError("API health check failed")
print(f"API: PASS status={health_status}")

database = Path.home() / "automation_lab" / "data" / "health.db"
with closing(sqlite3.connect(database)) as connection:
    row = connection.execute(
        "SELECT status FROM component_status WHERE component = ?",
        ("database",),
    ).fetchone()
if row is None or row[0] != "ready":
    raise RuntimeError("Database query returned an unexpected status")
print(f"DATABASE: PASS status={row[0]}")
```

## Grading

The grader runs the submitted script against the local fixture and checks all six required output lines: disk, memory, fast URL, expected slow-URL timeout, API status, and database query. Each section is worth points toward a 100-point score. The grader is a learning aid, not a tamper-resistant assessment.
