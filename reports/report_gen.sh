#!/bin/bash
# Report generator for syswatch; produces summary reports from logs

source "$(dirname "${BASH_SOURCE[0]}")/../utils/colors.sh"
source "$(dirname "${BASH_SOURCE[0]}")/../utils/helpers.sh"

report_path=""

generate_report() {
  local log_file="logs/syswatch.log"
  local reports_dir="logs/reports"
  mkdir -p "$reports_dir"

  local ts
  ts=$(date '+%Y%m%d_%H%M%S')
  report_path="$reports_dir/report_${ts}.txt"

  if [[ ! -f "$log_file" ]]; then
    print_warn "No data yet. Report not generated."
    return
  fi

  local host uptime alerts_count avg_cpu avg_ram
  host=$(get_hostname)
  uptime=$(get_uptime)
  alerts_count=$(grep -c "ALERT" "$log_file" 2>/dev/null || echo 0)
  avg_cpu=$(grep 'CPU=' "$log_file" 2>/dev/null | awk -F'CPU=' '{print $2}' | awk '{print $1}' | tr -d '%' | awk '{sum+=$1; n++} END {if (n>0) printf "%d", sum/n; else print "0"}')
  avg_ram=$(grep 'RAM=' "$log_file" 2>/dev/null | awk -F'RAM=' '{print $2}' | awk '{print $1}' | tr -d '%' | awk '{sum+=$1; n++} END {if (n>0) printf "%d", sum/n; else print "0"}')

  {
    printf "Syswatch Report\n"
    printf "Host: %s\n" "$host"
    printf "Generated: %s\n" "$(get_timestamp)"
    printf "Uptime: %s\n" "$uptime"
    printf "Alerts: %s\n" "$alerts_count"
    printf "Average CPU: %s%%\n" "$avg_cpu"
    printf "Average RAM: %s%%\n\n" "$avg_ram"
    printf "Alert log entries:\n"
    grep "ALERT" "$log_file" 2>/dev/null || true
  } | tee "$report_path"

  print_ok "Report written to $report_path"
}
