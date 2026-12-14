# Bash System Health Monitor

A lightweight Linux infrastructure monitoring tool that collects system information, evaluates resource utilization, generates timestamped reports, and supports automated daily execution using Cron.

## Overview

This project was developed as a hands-on Bash and DataOps exercise. It separates system data collection from execution management and logging, applying basic extraction, transformation, validation, and orchestration principles.

## Features

- User identity, groups, home directory, and login sessions
- Date, time, timezone, and calendar
- Login history, boot time, uptime, and load averages
- Hostname, operating system, kernel, and virtualization information
- CPU, RAM, swap, disk, and process statistics
- Threshold-based resource health checks
- Timestamped text reports and separate execution/error logs
- Daily automation using Cron

## Architecture

```mermaid
flowchart TD
    A[Cron or manual execution] --> B[run_report.sh]
    B --> C[system_report]
    C --> D[Linux commands]
    D --> E[Extraction and transformation]
    E --> F[Resource health checks]
    F --> G[Timestamped report]
    B --> H[Execution log]
    B --> I[Error log]
```

## Repository structure

```text
.
├── system_report       # System information and health checks
├── run_report.sh       # Execution and logging wrapper
├── README.md
├── .gitignore
├── reports/            # Generated locally; not tracked
└── logs/               # Generated locally; not tracked
```

## Requirements

- Ubuntu Linux (tested on Ubuntu 24.04.4 LTS in VMware)
- Bash, coreutils, grep, awk, procps, util-linux and systemd utilities
- `cal` (provided by `ncal` on the tested Ubuntu environment)
- Cron for scheduled execution

```bash
sudo apt update
sudo apt install git ncal cron
```

## Usage

Clone the repository:

```bash
git clone https://github.com/hagargamaz-del/bash-system-health-monitor.git
cd bash-system-health-monitor
chmod +x system_report run_report.sh
```

Display a report in the terminal:

```bash
bash system_report
```

Generate a timestamped report and execution logs:

```bash
bash run_report.sh
```

Inspect the results:

```bash
ls -lh reports/ logs/
cat logs/execution.log
cat logs/errors.log
```

## Health check thresholds

| Resource | Healthy | Warning | Critical |
|---|---|---|---|
| RAM | Below 80% | 80–89% | 90% or higher |
| Root filesystem | Below 80% | 80–89% | 90% or higher |
| Swap | Below 50% | 50–79% | 80% or higher |

These thresholds are illustrative, not universal production standards. Systems without configured swap receive an informational message.

## Sample output

The following excerpt contains resource measurements observed during testing, without machine identifiers or login details.

```text
---------- SYSTEM HEALTH CHECK ----------
[HEALTHY]  RAM usage: 37%
[HEALTHY]  Disk usage: 72%
[HEALTHY]  Swap usage: 11%
========================================
```

## Automated execution

Enable Cron:

```bash
sudo systemctl enable --now cron
systemctl is-active cron
```

Run `crontab -e` and add the following line, replacing the path with the absolute path to your local repository:

```cron
0 0 * * * /bin/bash /absolute/path/to/bash-system-health-monitor/run_report.sh
```

This schedules one report every day at midnight according to the system's scheduling timezone. The machine must be running at the scheduled time; standard Cron does not recover missed runs automatically.

Verify the configuration with `crontab -l` and inspect the execution log after a scheduled run.

```bash
crontab -l
tail -n 10 logs/execution.log
```

## Testing and results

| Check | Observed result |
|---|---|
| Manual report generation | Successful |
| Automated every-minute test | Eight generated reports observed |
| Report size | Approximately 4.9 KiB |
| Logged execution duration | Approximately 1–2 seconds |
| Generated file permissions | 600 (owner read/write) |
| Error log during initial manual test | Empty |
| Daily schedule | Configured; first midnight run not yet verified |

## Security and limitations

- Reports and logs may contain usernames, machine IDs, login history and process arguments. They are excluded from Git and should not be published without sanitization.
- The wrapper checks the generator's exit code, but individual command failures may not propagate to that code.
- Health checks are point-in-time measurements, not continuous monitoring; a successful run does not imply healthy resources.
- Historical boot/login records can be incomplete or inconsistent with current kernel uptime.
- Seven-day retention was proposed during development but its implementation and execution have not been verified.
- Log rotation, overlapping execution prevention and structured metric export are potential future improvements.

## Skills demonstrated

Bash scripting, Linux administration, command substitution, pipes, grep, awk, cut, functions, conditional logic, resource monitoring, output redirection, execution logging, Cron scheduling and DataOps fundamentals.

