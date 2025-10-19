# SysMonitor Pro - Technical Architecture

## Design Philosophy

The architecture of SysMonitor Pro is based on two core DevOps principles: **Modularity** and **Configuration as Code**. The goal is to create a tool that is easy to maintain, extend, and adapt to different environments without modifying the core logic.

## Directory Structure (Structure des Fichiers)

The project is organized into a clear and logical directory structure:

```
SysMonitor-Pro/
├── main.sh                    # Main orchestrator script.
├── config/
│   ├── settings.conf          # General settings (services, processes to watch).
│   └── thresholds.conf        # Alert thresholds (CPU, Memory limits).
├── lib/
│   ├── logger.sh              # Handles all logging functions.
│   ├── system_monitor.sh      # Functions for monitoring CPU, RAM, Disk.
│   ├── process_manager.sh     # Functions for process analysis.
│   ├── service_checker.sh     # Functions for checking systemd services.
│   └── network_utils.sh       # Functions for network diagnostics.
├── reports/
│   └── ...                    # Directory for generated HTML reports.
└── logs/
    └── sysmonitor.log         # Main log file for all operations.
```

-   **`main.sh`**: Acts as the entry point and orchestrator. It is responsible for loading configurations, sourcing the library modules, and calling the main functions in the correct order.
-   **`config/`**: This directory externalizes all configuration. This allows administrators to change the script's behavior (e.g., add a new service to monitor, change an alert threshold) without ever touching the source code.
-   **`lib/`**: Contains the core logic of the application, with each file representing a "module" responsible for a specific domain (e.g., `system_monitor.sh` only deals with system resources). This is known as **Separation of Concerns**.
-   **`reports/` & `logs/`**: These directories separate the output artifacts (reports and logs) from the source code, keeping the project clean.

## Execution Flow (Flux d'Exécution)

When `./main.sh` is executed, it performs the following steps in sequence:

1.  **Set Robustness**: Applies `set -e`, `set -u`, `set -o pipefail` to ensure the script exits safely on error.
2.  **Load Configuration**: Sources the `.conf` files from the `config/` directory to load all settings into shell variables.
3.  **Load Libraries**: Sources all the `.sh` script modules from the `lib/` directory, making their functions available to the main script.
4.  **Validate Prerequisites**: Checks if required directories exist and if necessary tools are installed.
5.  **Run Monitoring Modules**: Calls the main function from each module in a logical order:
    - `run_system_monitoring`
    - `run_process_monitoring`
    - `run_service_monitoring`
    - `run_network_monitoring`
6.  **Generate Report**: Calls the `generate_system_report` function, which aggregates data collected by the modules and creates the final HTML report.
7.  **Cleanup**: An `EXIT` trap is set to run a `cleanup` function, ensuring a clean exit regardless of how the script terminates.

This modular flow makes the script predictable and easy to debug.