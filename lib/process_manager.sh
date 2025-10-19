#!/bin/bash

# Global variable to store process monitoring results for the HTML report
PROCESS_METRICS=""

list_top_processes() {
    log_info "Listing top ${TOP_PROCESS_COUNT} processes by CPU consumption..."
    
    local top_procs=$(ps aux --sort=-%cpu | head -n $((TOP_PROCESS_COUNT + 1)))
    
    local proc_report="<pre>${top_procs}</pre>"
    PROCESS_METRICS+="<h4>Top ${TOP_PROCESS_COUNT} CPU Consumers</h4>${proc_report}"
    
    log_info "Top processes identified and logged."
}

find_zombie_processes() {
    log_info "Searching for zombie processes..."
    
    local zombie_count=$(ps aux | awk '{print $8}' | grep -c 'Z')

    if [[ "$zombie_count" -gt 0 ]]; then
        log_critical "CRITICAL: Found ${zombie_count} zombie processes! Immediate investigation required."
        PROCESS_METRICS+='<p class="critical">Zombie Processes: CRITICAL - Found '"${zombie_count}"' zombie process(es).</p>'
    else
        log_info "No zombie processes found."
        PROCESS_METRICS+='<p class="success">Zombie Processes: OK</p>'
    fi
}

monitor_specific_process() {
    log_info "Monitoring critical process: ${CRITICAL_PROCESS}"

    if [[ -z "$CRITICAL_PROCESS" || "$CRITICAL_PROCESS" == "none" ]]; then
        log_info "CRITICAL_PROCESS is not configured. Skipping."
        return 0
    fi
    
    if pgrep -x "$CRITICAL_PROCESS" > /dev/null; then
        log_info "Process '${CRITICAL_PROCESS}' is running."
        PROCESS_METRICS+='<p class="success">Critical Process ('"${CRITICAL_PROCESS}"'): Running</p>'
    else
        log_error "Process '${CRITICAL_PROCESS}' is NOT running."
        PROCESS_METRICS+='<p class="error">Critical Process ('"${CRITICAL_PROCESS}"'): STOPPED</p>'
    fi
}

kill_problematic_process() {
    local pid="$1"
    
    if [[ -z "$pid" ]]; then
        log_error "PID not provided for kill_problematic_process."
        return 1
    fi
    
    log_warning "Attempting graceful shutdown (SIGTERM) for PID: ${pid}"
    kill -TERM "$pid"
    sleep 5
    
    if ps -p "$pid" > /dev/null; then
        log_critical "Process ${pid} did not shut down gracefully. Forcing kill (SIGKILL)."
        kill -KILL "$pid"
        return 0
    else
        log_success "Process ${pid} shut down successfully."
        return 0
    fi
}


run_process_monitoring() {
    monitor_specific_process
    find_zombie_processes
    list_top_processes
}

add_process_analysis_section() {
    echo '<div class="section">'
    echo '<h2>2. Process Management Analysis</h2>'
    echo "${PROCESS_METRICS}"
    echo '</div>'
}