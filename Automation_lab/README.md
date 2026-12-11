# Python Automation Health Check Lab

Practice writing a Python health-check script that measures disk and memory utilization, checks HTTP latency and timeout behavior, queries an API endpoint, and verifies a database with SQL. All endpoints and data run locally in Docker; no external network access or third-party Python packages are needed.

## Run the lab

From this directory, build and start the interactive lab:

```sh
docker compose build
docker compose run --rm automation-lab
```

Docker Compose starts the local health-check target before opening the student shell. Inside the container, follow [STUDENT.md](STUDENT.md). Run the grader with:

```sh
bash /opt/automation-lab/grade.sh
```

The container and student work are discarded when you exit. Rebuild or rerun it for a clean attempt. See [INSTRUCTOR.md](INSTRUCTOR.md) for the answer key and grading details.
