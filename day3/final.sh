#!/bin/bash
# service_report.sh - Day 3: run service checks and save the output.
# Run as a NORMAL user (it uses sudo only where needed).
[[ $EUID -ne 0 ]] || { echo "Run as a normal user (not sudo): user services belong to your own session." >&2; exit 1; }

OUT="day3_report_$(date +%Y%m%d_%H%M%S).txt"

section() {   # $1 = title, rest = command
    local title=$1; shift
    echo "=================================================================="
    echo "$title"
    echo "Command: $*"
    echo "=================================================================="
    "$@" 2>&1 || echo "(command exited with an error or found nothing)"
    echo
}

{
    echo "DAY 3 SERVICE REPORT - $(hostname) - $(date '+%F %T') - user: $USER"
    echo
    section "1. Failed services (system)"             systemctl --failed --no-pager
    section "2. Currently running system services"    systemctl list-units --type=service --state=running --no-pager
    section "3. Installed system service unit files"  systemctl list-unit-files --type=service --no-pager
    section "4a. User services - loaded units"        systemctl --user list-units --type=service --no-pager
    section "4b. User services - unit files"          systemctl --user list-unit-files --type=service --no-pager
    section "5. Listening sockets and processes"      sudo ss -tulpn
} | tee "$OUT"

echo "Saved to $OUT"
