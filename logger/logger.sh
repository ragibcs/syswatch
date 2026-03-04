#!/bin/bash
# Logging utilities for syswatch; handles event logging and retention

LOG_DIR="logs"
LOG_FILE="$LOG_DIR/syswatch.log"
mkdir -p "$LOG_DIR"

log_event() {
  local level="$1"
  shift
  local msg="$*"
  local ts
  ts=$(date '+%Y-%m-%d %H:%M:%S')
  printf "%s [%s] %s\n" "$ts" "$level" "$msg" >> "$LOG_FILE"
}

log_metrics() {
  local cpu="$1" ram="$2" disk="$3"
  log_event "INFO" "CPU=${cpu}% RAM=${ram}% DISK=${disk}%"
}

rotate_logs() {
  if [[ -z "$LOG_RETENTION_DAYS" ]]; then
    return
  fi
  find "$LOG_DIR" -name "*.log" -mtime +"$LOG_RETENTION_DAYS" -delete 2>/dev/null
}
