#!/bin/bash
# CPU monitoring module: calculates CPU usage and displays CPU section

source "$(dirname "${BASH_SOURCE[0]}")/../utils/colors.sh"

get_cpu_usage() {
  local cpu_line1 cpu_line2 idle1 idle2 total1 total2 diff_idle diff_total usage
  cpu_line1=$(grep '^cpu ' /proc/stat)
  read -r _ user1 nice1 system1 idle1 iowait1 irq1 softirq1 steal1 guest1 guestnice1 <<<"$cpu_line1"
  total1=$(( user1 + nice1 + system1 + idle1 + iowait1 + irq1 + softirq1 + steal1 ))

  sleep 1

  cpu_line2=$(grep '^cpu ' /proc/stat)
  read -r _ user2 nice2 system2 idle2 iowait2 irq2 softirq2 steal2 guest2 guestnice2 <<<"$cpu_line2"
  total2=$(( user2 + nice2 + system2 + idle2 + iowait2 + irq2 + softirq2 + steal2 ))

  diff_idle=$(( idle2 - idle1 ))
  diff_total=$(( total2 - total1 ))
  if (( diff_total == 0 )); then
    usage=0
  else
    usage=$(( (100 * (diff_total - diff_idle)) / diff_total ))
  fi
  printf "%d" "$usage"
}

display_cpu() {
  local usage cores load1 load5 load15
  usage=$(get_cpu_usage)
  cores=$(nproc)
  read -r load1 load5 load15 _ < /proc/loadavg

  print_header "── CPU ──"
  draw_bar "$usage"
  printf "Cores: %s\n" "$cores"
  printf "Load avg: %s %s %s\n\n" "$load1" "$load5" "$load15"
}
