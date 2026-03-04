#!/bin/bash
# Process monitoring module: shows top processes by CPU and memory

source "$(dirname "${BASH_SOURCE[0]}")/../utils/colors.sh"

display_top_processes() {
  print_header "── PROCESSES ──"
  printf "By CPU (top 5)\n"
  ps aux --sort=-%cpu | awk 'NR>1 {printf "%-25.25s %6s%% %6s%%\n", $11, $3, $4; if (NR>=6) exit 0}' || true
  printf "\nBy MEM (top 5)\n"
  ps aux --sort=-%mem | awk 'NR>1 {printf "%-25.25s %6s%% %6s%%\n", $11, $3, $4; if (NR>=6) exit 0}' || true
  printf "\n"
}
