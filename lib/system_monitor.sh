#!/bin/bash

SYSTEM_METRICS=""


monitor_cpu_usage() {
    log_info "Monitoring CPU usage and load average..."
    local idle_cpu=$(vmstat 1 2 | tail -1 | awk '{print $15}')
    local cpu_usage=$((100 - idle_cpu))
    local load_avg_5min=$(uptime | awk -F'load average: ' '{print $2}' | awk -F', ' '{print $2}')
    local status="CPU Usage: ${cpu_usage}%, Load Avg (5min): ${load_avg_5min}"
    
    if (( cpu_usage > CPU_USAGE_THRESHOLD )); then
        log_critical "CRITICAL: High CPU Usage detected! ${cpu_usage}% (Threshold: ${CPU_USAGE_THRESHOLD}%)"
        SYSTEM_METRICS+='<p class="critical">CPU Status: CRITICAL - Usage: '"${cpu_usage}"'%</p>'
    else
        log_info "CPU usage is normal: ${cpu_usage}%"
        SYSTEM_METRICS+='<p class="success">CPU Status: OK - Usage: '"${cpu_usage}"'%</p>'
    fi
    log_info "$status"
}


monitor_memory_usage() {
    log_info "Monitoring Memory (RAM) usage..."
    
    local total_mem_kb=$(free -k | awk 'NR==2{print $2}')
    local used_mem_kb=$(free -k | awk 'NR==2{print $3}')
    
    local mem_usage=$(echo "scale=2; (${used_mem_kb} * 100) / ${total_mem_kb}" | bc)
    local mem_usage_int=${mem_usage%.*}

    local total_mem_gb=$(echo "scale=1; ${total_mem_kb} / 1048576" | bc)
    local used_mem_gb=$(echo "scale=1; ${used_mem_kb} / 1048576" | bc)

    local status="RAM Used: ${mem_usage}% (${used_mem_gb}GB / ${total_mem_gb}GB)"
    
    if (( mem_usage_int > MEMORY_USAGE_THRESHOLD )); then
        log_critical "CRITICAL: High Memory Usage detected! ${mem_usage}% (Threshold: ${MEMORY_USAGE_THRESHOLD}%)"
        SYSTEM_METRICS+='<p class="critical">RAM Status: CRITICAL - Usage: '"${mem_usage}"'%</p>'
    elif (( mem_usage_int > MEMORY_USAGE_THRESHOLD - 15 )); then
        SYSTEM_METRICS+='<p class="warning">RAM Status: WARNING - Usage: '"${mem_usage}"'%</p>'
    else
        SYSTEM_METRICS+='<p class="success">RAM Status: OK - Usage: '"${mem_usage}"'%</p>'
    fi

    log_info "$status"
}


monitor_disk_space() {
    log_info "Monitoring Disk Space usage by partition..."

    local critical_disks=0
    local disk_report="<table><tr><th>Filesystem</th><th>Usage %</th><th>Mounted On</th></tr>"

    df -P | tail -n +2 | grep -E '^/dev/' | grep -vE 'snap|loop' | while read -r filesystem size used avail percent mountpoint; do
        local usage_percent=${percent%\%} 
        
        local row_class="success"

        if (( usage_percent > DISK_SPACE_THRESHOLD )); then
            log_critical "CRITICAL: Disk space low on ${mountpoint} (${percent} used)"
            critical_disks=$((critical_disks + 1))
            row_class="critical"
        elif (( usage_percent > DISK_SPACE_THRESHOLD - 10 )); then
            log_warning "WARNING: Disk space low on ${mountpoint} (${percent} used)"
            row_class="warning"
        else
            log_info "Disk space on ${mountpoint} is OK (${percent} used)"
        fi
        
        disk_report+="<tr class=\"${row_class}\"><td>${filesystem}</td><td>${percent}</td><td>${mountpoint}</td></tr>"
    done
    
    disk_report+="</table>"
    
    if (( critical_disks > 0 )); then
        SYSTEM_METRICS+='<p class="critical">Disk Space Status: CRITICAL - Found '"${critical_disks}"' low disk space partitions.</p>'
    else
        SYSTEM_METRICS+='<p class="success">Disk Space Status: OK</p>'
    fi
    SYSTEM_METRICS+="<h4>Disk Details</h4>${disk_report}"
}


run_system_monitoring() {
    monitor_cpu_usage
    monitor_memory_usage
    monitor_disk_space
}

add_system_metrics_section() {
    echo '<div class="section">'
    echo '<h2>1. System Resources Status</h2>'
    echo "${SYSTEM_METRICS}"
    echo '</div>'
}