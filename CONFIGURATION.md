# SysMonitor Pro - Configuration Guide

## Introduction

SysMonitor Pro is designed to be highly configurable without needing to modify the source code. All customizations can be done through the files located in the `config/` directory.

---

### General Settings (`config/settings.conf`)

This file controls the general behavior of the script, such as which services and processes to monitor.

| Variable              | Description                                                                 | Example                                     |
| --------------------- | --------------------------------------------------------------------------- | ------------------------------------------- |
| `LOG_DIR`             | The path to the directory where log files will be stored.                   | `./logs`                                    |
| `REPORT_DIR`          | The path to the directory where HTML reports will be generated.             | `./reports`                                 |
| `CRITICAL_SERVICES`   | A space-separated list of critical systemd services to monitor.             | `"ssh cron rsyslog systemd-networkd"`       |
| `CRITICAL_PROCESS`    | The name of a specific process to check if it is running.                   | `"sshd"`                                    |
| `TOP_PROCESS_COUNT`   | The number of top resource-consuming processes to display in the report.    | `10`                                        |

---

### Alert Thresholds (`config/thresholds.conf`)

This file defines the thresholds that will trigger `CRITICAL` or `WARNING` alerts in the logs and reports.

| Variable                   | Description                                                                  | Default Value |
| -------------------------- | ---------------------------------------------------------------------------- | ------------- |
| `MEMORY_USAGE_THRESHOLD`   | The memory usage percentage above which a `CRITICAL` alert will be triggered.  | `85`          |
| `CPU_USAGE_THRESHOLD`      | The CPU usage percentage above which a `CRITICAL` alert will be triggered.     | `90`          |
| `DISK_SPACE_THRESHOLD`     | The disk usage percentage for any partition above which a `CRITICAL` alert will be triggered. | `95`          |
| `LOAD_AVG_THRESHOLD`       | The 5-minute system load average above which a `CRITICAL` alert could be triggered (optional). | `5.0`         |