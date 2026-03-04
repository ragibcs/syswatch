#!/bin/bash
# RAM monitoring module: reads /proc/meminfo and displays RAM section

source "$(dirname "${BASH_SOURCE[0]}")/../utils/colors.sh"

get_ram_stats() {
  local mem_total_kb=0 mem_available_kb=0
  while read -r key value _; do
    case "$key" in
      MemTotal:) mem_total_kb=$value ;;
      MemAvailable:) mem_available_kb=$value ;;
    esac
  done < /proc/meminfo

  local mem_used_kb=$(( mem_total_kb - mem_available_kb ))
  local percent_used=$(( mem_used_kb * 100 / mem_total_kb ))
  local used_mb=$(( mem_used_kb / 1024 ))
  local total_mb=$(( mem_total_kb / 1024 ))

  printf "%d %d %d\n" "$percent_used" "$used_mb" "$total_mb"
}

display_ram() {
  local percent used total
  read -r percent used total <<<"$(get_ram_stats)"

  local swap_total_kb=0 swap_free_kb=0
  while read -r key value _; do
    case "$key" in
      SwapTotal:) swap_total_kb=$value ;;
      SwapFree:) swap_free_kb=$value ;;
    esac
  done < /proc/meminfo
  local swap_used_mb=$(( (swap_total_kb - swap_free_kb) / 1024 ))
  local swap_total_mb=$(( swap_total_kb / 1024 ))

  print_header "── RAM ──"
  draw_bar "$percent"
  printf "Used: %d MB / %d MB\n" "$used" "$total"
  printf "Swap: %d MB / %d MB\n\n" "$swap_used_mb" "$swap_total_mb"
}
