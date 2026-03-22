#!/usr/bin/env bash
# ============================================================
#  ip_converter — Binary ↔ IP Address Converter
#  Author : you
#  Version: 1.0.0
#  License: MIT
# ============================================================

set -euo pipefail

# ── Colours ──────────────────────────────────────────────────
if [[ -t 1 ]]; then
  GREEN='\033[0;32m'  BGREEN='\033[1;32m'
  BLUE='\033[0;34m'   BBLUE='\033[1;34m'
  CYAN='\033[0;36m'   BCYAN='\033[1;36m'
  YELLOW='\033[1;33m' RED='\033[0;31m'
  BOLD='\033[1m'      DIM='\033[2m'
  RESET='\033[0m'
else
  GREEN='' BGREEN='' BLUE='' BBLUE='' CYAN='' BCYAN=''
  YELLOW='' RED='' BOLD='' DIM='' RESET=''
fi

# ── Constants ────────────────────────────────────────────────
readonly VERSION="1.0.0"
readonly SCRIPT_NAME="$(basename "$0")"

# ── Helpers ──────────────────────────────────────────────────
banner() {
  echo -e "${BGREEN}"
  echo '  ╔══════════════════════════════════════╗'
  echo '  ║     Binary  ↔  IP  Converter         ║'
  echo "  ║     v${VERSION}                           ║"
  echo '  ╚══════════════════════════════════════╝'
  echo -e "${RESET}"
}

usage() {
  echo -e "${BOLD}Usage:${RESET}"
  echo -e "  ${CYAN}${SCRIPT_NAME}${RESET} ${GREEN}[options]${RESET} [value]"
  echo
  echo -e "${BOLD}Modes:${RESET}"
  echo -e "  ${YELLOW}-b${RESET}, ${YELLOW}--bin-to-ip${RESET}   Convert binary → IP  (e.g. 11000000.10101000.00000001.00000001)"
  echo -e "  ${YELLOW}-i${RESET}, ${YELLOW}--ip-to-bin${RESET}   Convert IP → binary  (e.g. 192.168.1.1)"
  echo
  echo -e "${BOLD}Options:${RESET}"
  echo -e "  ${YELLOW}-c${RESET}, ${YELLOW}--cidr${RESET}        Show CIDR / subnet info alongside"
  echo -e "  ${YELLOW}-v${RESET}, ${YELLOW}--verbose${RESET}     Show per-octet breakdown table"
  echo -e "  ${YELLOW}-q${RESET}, ${YELLOW}--quiet${RESET}       Print result only (pipe-friendly)"
  echo -e "  ${YELLOW}-h${RESET}, ${YELLOW}--help${RESET}        Show this help"
  echo -e "  ${YELLOW}-V${RESET}, ${YELLOW}--version${RESET}     Show version"
  echo
  echo -e "${BOLD}Interactive mode:${RESET}"
  echo -e "  Run ${CYAN}${SCRIPT_NAME}${RESET} with no arguments to enter the interactive menu."
  echo
  echo -e "${BOLD}Examples:${RESET}"
  echo -e "  ${DIM}# One-shot conversions${RESET}"
  echo -e "  ${CYAN}${SCRIPT_NAME}${RESET} ${YELLOW}-b${RESET} 11000000.10101000.00000001.00000001"
  echo -e "  ${CYAN}${SCRIPT_NAME}${RESET} ${YELLOW}-i${RESET} 192.168.1.1"
  echo
  echo -e "  ${DIM}# With verbose octet table${RESET}"
  echo -e "  ${CYAN}${SCRIPT_NAME}${RESET} ${YELLOW}-i -v${RESET} 10.0.0.255"
  echo
  echo -e "  ${DIM}# Pipe-friendly quiet mode${RESET}"
  echo -e "  echo 192.168.1.1 | ${CYAN}${SCRIPT_NAME}${RESET} ${YELLOW}-iq${RESET}"
  echo
  echo -e "  ${DIM}# Show subnet info${RESET}"
  echo -e "  ${CYAN}${SCRIPT_NAME}${RESET} ${YELLOW}-ic${RESET} 192.168.1.1"
}

die() { echo -e "${RED}error:${RESET} $*" >&2; exit 1; }

# ── Core conversion ──────────────────────────────────────────
bin_to_dec() {           # args: binary-string
  local b="$1"
  [[ "$b" =~ ^[01]{8}$ ]] || return 1
  echo $(( 2#${b} ))
}

dec_to_bin() {           # args: decimal 0-255
  local d="$1"
  [[ "$d" =~ ^[0-9]+$ ]] && (( d >= 0 && d <= 255 )) || return 1
  printf '%08d\n' "$(echo "obase=2; $d" | bc)"
}

# ── Validation ───────────────────────────────────────────────
validate_binary_ip() {
  local input="$1"
  IFS='.' read -ra parts <<< "$input"
  (( ${#parts[@]} == 4 )) || die "Expected 4 octets separated by dots, got ${#parts[@]}."
  for p in "${parts[@]}"; do
    [[ "$p" =~ ^[01]{8}$ ]] || die "Octet '${p}' is not 8 bits of 0s and 1s."
  done
}

validate_dotted_ip() {
  local input="$1"
  IFS='.' read -ra parts <<< "$input"
  (( ${#parts[@]} == 4 )) || die "Expected 4 octets separated by dots, got ${#parts[@]}."
  for p in "${parts[@]}"; do
    [[ "$p" =~ ^[0-9]+$ ]] && (( p <= 255 )) || \
      die "Octet '${p}' is not a valid decimal (0–255)."
  done
}

# ── Conversion drivers ───────────────────────────────────────
binary_to_ip() {
  local input="$1"
  validate_binary_ip "$input"
  IFS='.' read -ra octets <<< "$input"
  local result="" decs=()
  for o in "${octets[@]}"; do
    local d; d=$(bin_to_dec "$o")
    decs+=("$d")
    result+="${d}."
  done
  echo "${result%.}"
}

ip_to_binary() {
  local input="$1"
  validate_dotted_ip "$input"
  IFS='.' read -ra octets <<< "$input"
  local result="" bins=()
  for o in "${octets[@]}"; do
    local b; b=$(dec_to_bin "$o")
    bins+=("$b")
    result+="${b}."
  done
  echo "${result%.}"
}

# ── Display helpers ──────────────────────────────────────────
print_octet_table() {   # args: mode(b2i|i2b) input output
  local mode="$1" input="$2" output="$3"
  IFS='.' read -ra in_parts  <<< "$input"
  IFS='.' read -ra out_parts <<< "$output"
  echo
  echo -e "  ${BOLD}Octet breakdown:${RESET}"
  printf '  %-6s %-12s %-12s\n' "#" "Decimal" "Binary"
  echo -e "  ${DIM}──────────────────────────────${RESET}"
  for i in 0 1 2 3; do
    if [[ "$mode" == "b2i" ]]; then
      printf "  ${YELLOW}%-6s${RESET} ${BCYAN}%-12s${RESET} ${DIM}%-12s${RESET}\n" \
        "oct.$((i+1))" "${out_parts[$i]}" "${in_parts[$i]}"
    else
      printf "  ${YELLOW}%-6s${RESET} ${BCYAN}%-12s${RESET} ${DIM}%-12s${RESET}\n" \
        "oct.$((i+1))" "${in_parts[$i]}" "${out_parts[$i]}"
    fi
  done
  echo
}

print_cidr_info() {    # args: dotted-ip
  local ip="$1"
  IFS='.' read -ra o <<< "$ip"

  # Classify
  local class type
  if   (( o[0] >= 1   && o[0] <= 126 )); then class="A"; type="Public"
  elif (( o[0] == 10  ));                 then class="A"; type="Private (RFC 1918)"
  elif (( o[0] == 127 ));                 then class="A"; type="Loopback"
  elif (( o[0] >= 128 && o[0] <= 191 )); then class="B"; type="Public"
  elif (( o[0] == 172 && o[1] >= 16 && o[1] <= 31 )); then class="B"; type="Private (RFC 1918)"
  elif (( o[0] >= 192 && o[0] <= 223 )); then class="C"; type="Public"
  elif (( o[0] == 192 && o[1] == 168 )); then class="C"; type="Private (RFC 1918)"
  elif (( o[0] >= 224 && o[0] <= 239 )); then class="D"; type="Multicast"
  else class="E"; type="Reserved"
  fi

  # Default subnet mask per class
  local mask hosts
  case "$class" in
    A) mask="255.0.0.0"     ; hosts="16,777,214" ;;
    B) mask="255.255.0.0"   ; hosts="65,534"     ;;
    C) mask="255.255.255.0" ; hosts="254"         ;;
    *) mask="N/A"           ; hosts="N/A"         ;;
  esac

  echo
  echo -e "  ${BOLD}Network info:${RESET}"
  printf "  %-18s ${CYAN}%s${RESET}\n" "Class:"        "$class"
  printf "  %-18s ${CYAN}%s${RESET}\n" "Type:"         "$type"
  printf "  %-18s ${CYAN}%s${RESET}\n" "Default mask:"  "$mask"
  printf "  %-18s ${CYAN}%s${RESET}\n" "Usable hosts:"  "$hosts"
  echo
}

print_result() {        # args: mode quiet verbose cidr input output
  local mode="$1" quiet="$2" verbose="$3" cidr="$4" input="$5" output="$6"

  if [[ "$quiet" == "1" ]]; then
    echo "$output"
    return
  fi

  echo
  if [[ "$mode" == "b2i" ]]; then
    echo -e "  ${DIM}Binary  ${RESET}${BOLD}${input}${RESET}"
    echo -e "  ${GREEN}▶${RESET}       "
    echo -e "  ${DIM}IP addr ${RESET}${BGREEN}${output}${RESET}"
  else
    echo -e "  ${DIM}IP addr ${RESET}${BOLD}${input}${RESET}"
    echo -e "  ${GREEN}▶${RESET}       "
    echo -e "  ${DIM}Binary  ${RESET}${BCYAN}${output}${RESET}"
  fi

  [[ "$verbose" == "1" ]] && print_octet_table "$mode" "$input" "$output"
  [[ "$cidr"    == "1" ]] && {
    local ip
    [[ "$mode" == "b2i" ]] && ip="$output" || ip="$input"
    print_cidr_info "$ip"
  }
  echo
}

# ── Interactive menu ─────────────────────────────────────────
interactive_mode() {
  banner
  echo -e "  ${DIM}Press Ctrl-C at any time to exit.${RESET}"
  echo

  while true; do
    echo -e "${BOLD}  Choose a conversion:${RESET}"
    echo -e "   ${YELLOW}1${RESET}) Binary → IP"
    echo -e "   ${YELLOW}2${RESET}) IP → Binary"
    echo -e "   ${YELLOW}q${RESET}) Quit"
    echo
    read -rp "  Choice: " choice

    case "$choice" in
      q|Q|quit|exit) echo -e "\n  ${DIM}Bye!${RESET}"; exit 0 ;;
      1|b|bin)
        read -rp "  Binary IP (e.g. 11000000.10101000.00000001.00000001): " value
        local result; result=$(binary_to_ip "$value")
        print_result "b2i" "0" "1" "1" "$value" "$result"
        ;;
      2|i|ip)
        read -rp "  IP address (e.g. 192.168.1.1): " value
        local result; result=$(ip_to_binary "$value")
        print_result "i2b" "0" "1" "1" "$value" "$result"
        ;;
      *) echo -e "\n  ${RED}Invalid choice.${RESET}\n" ;;
    esac
  done
}

# ── Argument parsing ─────────────────────────────────────────
main() {
  # No args → interactive
  [[ $# -eq 0 ]] && interactive_mode

  local mode="" quiet="0" verbose="0" cidr="0" value=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      -b|--bin-to-ip) mode="b2i"    ; shift ;;
      -i|--ip-to-bin) mode="i2b"    ; shift ;;
      -q|--quiet)     quiet="1"     ; shift ;;
      -v|--verbose)   verbose="1"   ; shift ;;
      -c|--cidr)      cidr="1"      ; shift ;;
      -h|--help)      banner; usage ; exit 0 ;;
      -V|--version)   echo "$SCRIPT_NAME v$VERSION"; exit 0 ;;
      # Combined short flags e.g. -iqv
      -[biqvc]*)
        flags="${1:1}"
        shift
        for (( j=0; j<${#flags}; j++ )); do
          case "${flags:$j:1}" in
            b) mode="b2i"  ;;
            i) mode="i2b"  ;;
            q) quiet="1"   ;;
            v) verbose="1" ;;
            c) cidr="1"    ;;
            *) die "Unknown flag: -${flags:$j:1}" ;;
          esac
        done
        ;;
      -*) die "Unknown option: $1" ;;
      *)  value="$1"; shift ;;
    esac
  done

  # Read from stdin if value not given as arg (pipe support)
  if [[ -z "$value" ]]; then
    if [[ ! -t 0 ]]; then
      read -r value
    else
      die "No input value supplied. Run '${SCRIPT_NAME} --help' for usage."
    fi
  fi

  [[ -z "$mode" ]] && die "No mode specified. Use -b (binary→IP) or -i (IP→binary)."

  local result
  if [[ "$mode" == "b2i" ]]; then
    result=$(binary_to_ip "$value")
  else
    result=$(ip_to_binary "$value")
  fi

  print_result "$mode" "$quiet" "$verbose" "$cidr" "$value" "$result"
}

main "$@"
