#!/bin/bash

SERVICE_METRICS=""

check_critical_services() {
    log_info "Checking critical system services: ${CRITICAL_SERVICES}..."
    
    local failed_services=()
    local service_report="<table><tr><th>Service</th><th>Status</th></tr>"

    for service in ${CRITICAL_SERVICES}; do
        local status="OK"
        local status_class="success"
        
        if ! systemctl is-active --quiet "$service"; then
            failed_services+=("$service")
            status="INACTIVE/FAILED"
            status_class="critical"
            log_critical "Service ${service} is INACTIVE or FAILED."
        else
            log_info "Service ${service} is running (Active)."
        fi
        
        service_report+="<tr class=\"${status_class}\"><td>${service}</td><td>${status}</td></tr>"
    done

    service_report+="</table>"
    
    if [[ ${#failed_services[@]} -gt 0 ]]; then
        SERVICE_METRICS+='<p class="critical">Critical Services Status: FAILED - '"${#failed_services[@]}"' service(s) are down.</p>'
        SERVICE_METRICS+="<h4>Service Details</h4>${service_report}"
        return 1
    fi
    
    SERVICE_METRICS+='<p class="success">Critical Services Status: OK - All monitored services are active.</p>'
    SERVICE_METRICS+="<h4>Service Details</h4>${service_report}"
    return 0
}

restart_failed_service() {
    local service_name="$1"
    
    if [[ -z "$service_name" ]]; then
        log_error "Service name not provided for restart_failed_service."
        return 1
    fi
    
    log_warning "Attempting to restart failed service: ${service_name}..."
    
    if ! systemctl is-active --quiet "$service_name"; then
        if systemctl restart "$service_name"; then
            sleep 3 
            if systemctl is-active --quiet "$service_name"; then
                log_success "Service ${service_name} successfully restarted and is now active."
                return 0
            else
                log_critical "Service ${service_name} failed to restart. Manual intervention required."
                return 1
            fi
        else
            log_error "systemctl restart failed for ${service_name}."
            return 1
        fi
    else
        log_info "Service ${service_name} is already active, no restart needed."
        return 0
    fi
}

run_service_monitoring() {
    if ! check_critical_services; then
        for failed_service in ${failed_services[@]}; do
            restart_failed_service "$failed_service"
        done
    fi
}

add_service_status_section() {
    echo '<div class="section">'
    echo '<h2>3. System Services Status</h2>'
    echo "${SERVICE_METRICS}"
    echo '</div>'
}