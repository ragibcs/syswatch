#!/bin/bash
# syswatch main entrypoint: orchestrates modules, logging, alerts, and CLI

set -euo pipefail
shopt -s lastpipe

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

source "config/thresholds.conf"
source "utils/colors.sh"
source "utils/helpers.sh"
source "modules/cpu_monitor.sh"
source "modules/ram_monitor.sh"
source "modules/disk_monitor.sh"
source "modules/process_monitor.sh"
source "logger/logger.sh"
source "alerts/alert_engine.sh"
source "reports/report_gen.sh"

MONITOR_INTERVAL_OVERRIDE=""
RUN_ONCE=0
RUN_REPORT=0

usage() {
  cat <<USAGE
Usage: $0 [--report] [--once] [--interval N] [--help]
  --report       Generate report from logs and exit
  --once         Run a single snapshot and exit
  --interval N   Override monitor interval seconds
  --help         Show this help and exit
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --report) RUN_REPORT=1; shift ;;
    --once) RUN_ONCE=1; shift ;;
    --interval) MONITOR_INTERVAL_OVERRIDE="$2"; shift 2 ;;
    --help) usage; exit 0 ;;
    *) echo "Unknown option: $1"; usage; exit 1 ;;
  esac
done

if [[ -n "$MONITOR_INTERVAL_OVERRIDE" ]]; then
  MONITOR_INTERVAL="$MONITOR_INTERVAL_OVERRIDE"
fi

if (( RUN_REPORT )); then
  generate_report
  exit 0
fi

trap 'printf "\nExiting... generating report.\n"; generate_report; exit 0' SIGINT

rotate_logs

while true; do
  draw_dashboard_header

  cpu=$(get_cpu_usage)
  read -r ram_pct ram_used ram_total swap_used swap_total <<<"$(get_ram_stats)"
  disk_pct=$(df / --output=pcent | awk 'NR==2 {gsub("%","",$1); print $1}')

  display_cpu
  display_ram
  display_disk
  display_top_processes

  print_header "── ALERTS ──"
  run_alert_checks "$cpu" "$ram_pct" "$disk_pct"
  log_metrics "$cpu" "$ram_pct" "$disk_pct"

  printf "Refresh every %ss — Ctrl+C to exit\n" "$MONITOR_INTERVAL"

  if (( RUN_ONCE )); then
    break
  fi
  sleep "$MONITOR_INTERVAL"
done
