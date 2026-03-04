#!/bin/bash
# Helper utilities shared across modules for syswatch dashboard
# Provides timestamps, hostname/uptime info, command checks, and dashboard header rendering.

get_timestamp() {
  local now
  now=$(date '+%Y-%m-%d %H:%M:%S')
  printf "%s" "$now"
}

get_hostname() {
  local host_cmd host
  host_cmd=$(command -v hostname || true)
  if [[ -n "$host_cmd" ]]; then
    host=$($host_cmd)
  elif [[ -f /proc/sys/kernel/hostname ]]; then
    host=$(cat /proc/sys/kernel/hostname)
  else
    host="unknown"
  fi
  printf "%s" "$host"
}

get_uptime() {
  local up
  up=$(uptime -p)
  printf "%s" "$up"
}

check_command() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf "Required command missing: %s\n" "$cmd" >&2
    exit 1
  fi
}

draw_dashboard_header() {
  local host ts width border_line
  host=$(get_hostname)
  ts=$(get_timestamp)

  clear
  width=$(tput cols 2>/dev/null || echo 80)
  border_line=$(printf '─%.0s' $(seq 1 "$width"))
  printf "┌%s┐\n" "$border_line"
  printf "│ %-*s │\n" $((width - 2)) "syswatch — $host — $ts"
  printf "└%s┘\n\n" "$border_line"
}
