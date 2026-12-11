# Student Exercise: Write a Python Health Check

## Goal

Write a Python 3 script that performs local resource checks and probes three HTTP URLs. Use only the Python standard library. The local lab endpoints are deterministic and do not require internet access.

## 1. Create your script

Work in `~/automation_lab` and create `health_check.py`. Your script must:

1. Measure root filesystem utilization using `shutil.disk_usage("/")`. Report the used percentage and free bytes.
2. Read `/proc/meminfo` and calculate memory utilization from `MemTotal` and `MemAvailable`. Report the used percentage and available bytes.
3. Request `http://health-target:8080/fast`. Report the HTTP status and elapsed time.
4. Request `http://health-target:8080/slow` using a 2-second timeout. The endpoint deliberately takes longer than two seconds, so report that the expected timeout occurred. Do not wait for its full response.
5. Request `http://health-target:8080/health` and report its HTTP status.
6. Open `~/automation_lab/data/health.db` with Python's built-in `sqlite3` module. Run:

   ```sql
   SELECT status FROM component_status WHERE component = 'database';
   ```

   Report the returned status; the expected value is `ready`.

Use Python's `urllib.request` for HTTP requests and handle the timeout exception without treating the expected timeout as a script failure. Keep the 2-second timeout explicit.

## 2. Output contract

Print one line for each result using these labels and values. The grader checks for these lines:

```text
DISK: usage=<number>% free=<number> bytes
MEMORY: usage=<number>% available=<number> bytes
FAST_URL: PASS status=200 latency=<number>s
SLOW_URL: PASS timed_out=true timeout=2s
API: PASS status=200
DATABASE: PASS status=ready
```

For example, `<number>` is a value you calculate at runtime; do not hard-code measurements. The slow URL is designed to time out and that expected timeout counts as a successful check.

## 3. Run and grade

Run the script and save a copy of its output if you want to review it:

```sh
cd ~/automation_lab
python3 health_check.py | tee health-check-output.txt
bash /opt/automation-lab/grade.sh
```

The grader runs your script against the live local service and checks its output. It does not prove that you typed the code yourself, so be ready to explain your timeout handling, memory calculation, and SQL query.
