#!/bin/bash
# Disk monitoring module: shows disk usage per mount

source "$(dirname "${BASH_SOURCE[0]}")/../utils/colors.sh"

display_disk() {
  print_header "── DISK ──"
  df -h --output=source,size,used,avail,pcent,target | awk 'NR>1 && $1!~/(tmpfs|devtmpfs|overlay)/ {printf "%s %s %s %s %s %s\n", $1,$2,$3,$4,$5,$6}' | while read -r src size used avail pcent target; do
    local pct_val
    pct_val=${pcent%%%}
    printf "%s (%s): %s used / %s free / %s total\n" "$target" "$src" "$used" "$avail" "$size"
    draw_bar "$pct_val"
  done
  printf "\n"
}
