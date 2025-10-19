#!/bin/bash

# Global variable to store network monitoring results for the HTML report
NETWORK_METRICS=""


check_network_connectivity() {
    log_info "Checking external network connectivity (ping 8.8.8.8)..."
    
    
    if ping -c 4 8.8.8.8 > /dev/null 2>&1; then
        log_success "External network connectivity: OK"
        NETWORK_METRICS+='<p class="success">External Connectivity (8.8.8.8): OK</p>'
        return 0
    else
        log_critical "CRITICAL: Failed to reach external network (8.8.8.8). Check routing/firewall."
        NETWORK_METRICS+='<p class="critical">External Connectivity: FAILED</p>'
        return 1
    fi
}


monitor_network_interfaces() {
    log_info "Monitoring network interfaces status..."
    
    local iface_report="<table><tr><th>Interface</th><th>Status</th><th>IP Address</th></tr>"
    local interfaces=$(ip -o link show | awk -F': ' '{print $2}')
    local interface_down_count=0

    for iface in $interfaces; do
        local status=$(ip link show "$iface" | grep -E 'state (UP|DOWN|UNKNOWN)' | awk '{print $9}')
        local ip_addr=$(ip -4 addr show dev "$iface" | grep inet | awk '{print $2}' | cut -d/ -f1 | head -1)

        local status_class="success"
        if [[ "$status" != "UP" ]]; then
            interface_down_count=$((interface_down_count + 1))
            status_class="critical"
        fi

        iface_report+="<tr class=\"${status_class}\"><td>${iface}</td><td>${status}</td><td>${ip_addr:-N/A}</td></tr>"
    done
    
    iface_report+="</table>"

    if [[ "$interface_down_count" -gt 0 ]]; then
        NETWORK_METRICS+='<p class="critical">Interface Status: CRITICAL - '"${interface_down_count}"' interface(s) are down.</p>'
    else
        NETWORK_METRICS+='<p class="success">Interface Status: OK</p>'
    fi
    NETWORK_METRICS+="<h4>Interface Details</h4>${iface_report}"
}


check_open_ports() {
    log_info "Checking open critical ports (22, 80, 443)..."
    
    local open_ports=$(ss -tuln | grep -E ':(22|80|443) ' | awk '{print $5}' | sed 's/.*://' | sort -u | tr '\n' ' ')

    if [[ -n "$open_ports" ]]; then
        log_info "Open critical ports found: ${open_ports}"
        NETWORK_METRICS+='<p class="warning">Open Critical Ports: Detected ('"${open_ports}"')</p>'
    else
        log_info "No critical ports (22, 80, 443) found open."
        NETWORK_METRICS+='<p class="success">Open Critical Ports: OK</p>'
    fi
}


run_network_monitoring() {
    check_network_connectivity
    monitor_network_interfaces
    check_open_ports
}


add_network_analysis_section() {
    echo '<div class="section">'
    echo '<h2>4. Network Connectivity & Status</h2>'
    echo "${NETWORK_METRICS}"
    echo '</div>'
}