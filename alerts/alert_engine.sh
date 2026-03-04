#!/bin/bash
# Alert engine for syswatch; checks thresholds and triggers notifications

source "$(dirname "${BASH_SOURCE[0]}")/../config/thresholds.conf"
source "$(dirname "${BASH_SOURCE[0]}")/../utils/colors.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../logger/logger.sh"

check_threshold() {
  local metric="$1"
  local value="$2"
  local threshold="$3"

  if (( value >= threshold )); then
    print_alert "ALERT: ${metric} at ${value}% (threshold ${threshold}%)"
    log_event "ALERT" "${metric}=${value}% threshold=${threshold}%"
    if [[ "$ENABLE_NOTIFY" -eq 1 ]] && command -v notify-send >/dev/null 2>&1; then
      notify-send "syswatch alert" "${metric} at ${value}% (>= ${threshold}%)"
    fi
    return 1
  fi
  return 0
}

run_alert_checks() {
  local cpu="$1" ram="$2" disk="$3"
  check_threshold "CPU" "$cpu" "$CPU_THRESHOLD"
  check_threshold "RAM" "$ram" "$RAM_THRESHOLD"
  check_threshold "DISK" "$disk" "$DISK_THRESHOLD"
}
