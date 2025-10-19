#!/bin/bash

set -e
set -u
set -o pipefail

SCRIPT_DIR="$(dirname "$0")"

source "${SCRIPT_DIR}/config/settings.conf"
source "${SCRIPT_DIR}/config/thresholds.conf"

source "${SCRIPT_DIR}/lib/logger.sh"

source "${SCRIPT_DIR}/lib/system_monitor.sh"
source "${SCRIPT_DIR}/lib/process_manager.sh"
source "${SCRIPT_DIR}/lib/service_checker.sh"
source "${SCRIPT_DIR}/lib/network_utils.sh"

cleanup() {
    local exit_code=$?
    mkdir -p "$LOG_DIR"
    log_info "Initiating cleanup and script termination with exit code: $exit_code"
    exit "$exit_code"
}
trap cleanup EXIT INT TERM

validate_prerequisites() {
    log_info "Validating prerequisites (directories, tools)..."
    local required_dirs=("$LOG_DIR" "$REPORT_DIR")
    for dir in "${required_dirs[@]}"; do
        if [[ ! -d "$dir" ]]; then
            mkdir -p "$dir" || { log_critical "Failed to create directory $dir. Check permissions."; return 1; }
        fi
    done
    
    for cmd in bc awk ps systemctl ip; do
        if ! command -v "$cmd" > /dev/null 2>&1; then
            log_critical "Required command '$cmd' is not installed or not in PATH."
            return 1
        fi
    done
    return 0
}

generate_system_report() {
    local timestamp=$(date +%Y%m%d_%H%M%S)
    local report_file="${REPORT_DIR}/system_report_${timestamp}.html"

    cat > "$report_file" << EOF
<!DOCTYPE html>
<html>
<head>
    <title>SysMonitor Pro - System Report</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f4f7f6; }
        .header { background: #2c3e50; color: white; padding: 20px; border-radius: 5px 5px 0 0; }
        .section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; background-color: white; border-radius: 5px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        h1, h2, h3, h4 { color: #34495e; }
        .critical { background: #e74c3c; color: white; padding: 5px; border-radius: 3px; font-weight: bold; }
        .error { background: #e74c3c; color: white; padding: 5px; border-radius: 3px; font-weight: bold; }
        .warning { background: #f39c12; color: white; padding: 5px; border-radius: 3px; font-weight: bold; }
        .success { background: #27ae60; color: white; padding: 5px; border-radius: 3px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { padding: 8px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background-color: #ecf0f1; }
        pre { background-color: #f8f8f8; padding: 10px; border: 1px solid #ccc; overflow-x: auto; }
    </style>
</head>
<body>
    <div class="header">
        <h1>SysMonitor Pro - Automated System Report</h1>
        <p>Generated On: $(date)</p>
        <p>Server Hostname: $(hostname)</p>
    </div>
EOF

    add_system_metrics_section >> "$report_file"
    add_process_analysis_section >> "$report_file"
    add_service_status_section >> "$report_file"
    add_network_analysis_section >> "$report_file"

    echo "</body></html>" >> "$report_file"
    
    log_success "Report successfully generated: $report_file"
}

main() {
    log_info "***************************************"
    log_info "Starting SysMonitor Pro Orchestration"
    log_info "***************************************"

    validate_prerequisites || return 1

    log_info "Running System Monitoring Module..."
    run_system_monitoring

    log_info "Running Process Manager Module..."
    run_process_monitoring

    log_info "Running Service Checker Module..."
    run_service_monitoring

    log_info "Running Network Utils Module..."
    run_network_monitoring

    log_info "Generating system health report..."
    generate_system_report

    log_info "***************************************"
    log_success "SysMonitor Pro run finished successfully."
    log_info "***************************************"
}

main "$@"