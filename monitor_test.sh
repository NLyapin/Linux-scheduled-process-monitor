#!/bin/bash

# Мониторинг процесса test
PROCESS_NAME="test"
MONITORING_URL="https://test.com/monitoring/test/api"
LOG_FILE="/var/log/monitoring.log"
PID_FILE="/var/run/monitor_test.pid"

log_message() {
    local message="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $message" >> "$LOG_FILE"
}

check_monitoring_server() {
    local url="$1"
    local timeout=10
    if curl -s --max-time "$timeout" --connect-timeout "$timeout" "$url" > /dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

send_monitoring_data() {
    local url="$1"
    local process_pid="$2"
    local timestamp=$(date -Iseconds)
    local json_data=$(cat <<EOF
{
    "process_name": "$PROCESS_NAME",
    "pid": $process_pid,
    "status": "running",
    "timestamp": "$timestamp",
    "hostname": "$(hostname)"
}
EOF
)
    
    local response=$(curl -s --max-time 10 \
        -H "Content-Type: application/json" \
        -d "$json_data" \
        "$url" 2>&1)

    local curl_exit_code=$?

    if [ $curl_exit_code -eq 0 ]; then
        log_message "SUCCESS: Monitoring data sent successfully for process $PROCESS_NAME (PID: $process_pid)"
        return 0
    else
        log_message "ERROR: Failed to send monitoring data. Curl exit code: $curl_exit_code, Response: $response"
        return 1
    fi
}

check_process() {
    local pids=$(pgrep -f "$PROCESS_NAME")
    
    if [ -z "$pids" ]; then
        return 1
    fi
    local current_pid=$(echo "$pids" | head -n1)
    echo "$current_pid"
    return 0
}

main() {
    if [ ! -w "$(dirname "$LOG_FILE")" ]; then
        echo "ERROR: No write permission to log directory $(dirname "$LOG_FILE")" >&2
        exit 1
    fi

    local current_pid
    if ! current_pid=$(check_process); then
        exit 0
    fi
    local was_restarted=false
    if [ -f "$PID_FILE" ]; then
        local previous_pid=$(cat "$PID_FILE")
        if [ "$previous_pid" != "$current_pid" ]; then
            was_restarted=true
            log_message "INFO: Process $PROCESS_NAME was restarted. Previous PID: $previous_pid, Current PID: $current_pid"
        fi
    else
        was_restarted=true
        log_message "INFO: Process $PROCESS_NAME monitoring started. Current PID: $current_pid"
    fi
    echo "$current_pid" > "$PID_FILE"

    if ! check_monitoring_server "$MONITORING_URL"; then
        log_message "ERROR: Monitoring server $MONITORING_URL is not accessible"
        exit 1
    fi
    if ! send_monitoring_data "$MONITORING_URL" "$current_pid"; then
        log_message "ERROR: Failed to send monitoring data to $MONITORING_URL"
        exit 1
    fi
}

main "$@"
