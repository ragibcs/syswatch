#!/bin/bash
# Color utilities and rendering helpers for the syswatch dashboard
# Provides ANSI color codes, message printers, and a colorized progress bar renderer.

RED="\033[0;31m"
YELLOW="\033[0;33m"
GREEN="\033[0;32m"
CYAN="\033[0;36m"
BOLD="\033[1m"
RESET="\033[0m"

print_header() {
  local msg="$1"
  printf "%b%b%s%b\n" "$BOLD" "$CYAN" "$msg" "$RESET"
}

print_ok() {
  local msg="$1"
  printf "%b%s%b\n" "$GREEN" "$msg" "$RESET"
}

print_warn() {
  local msg="$1"
  printf "%b%s%b\n" "$YELLOW" "$msg" "$RESET"
}

print_alert() {
  local msg="$1"
  printf "%b%s%b\n" "$RED" "$msg" "$RESET"
}

# draw_bar <percent> [width]
draw_bar() {
  local percent="$1"
  local width="${2:-40}"
  if [[ -z "$percent" ]]; then percent=0; fi
  if (( percent < 0 )); then percent=0; fi
  if (( percent > 100 )); then percent=100; fi

  local filled=$(( percent * width / 100 ))
  local empty=$(( width - filled ))
  local color="$GREEN"
  if (( percent >= 80 )); then
    color="$RED"
  elif (( percent >= 60 )); then
    color="$YELLOW"
  fi

  printf "%b" "$color"
  local i
  for (( i = 0; i < filled; i++ )); do printf "█"; done
  for (( i = 0; i < empty; i++ )); do printf "░"; done
  printf " %d%%%b\n" "$percent" "$RESET"
}
