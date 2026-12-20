#!/bin/bash
# user_services.sh - Day 3, Task 1: enable and start user-level services.
# Run as a NORMAL user (no sudo).  Usage: ./user_services.sh [service ...]
[[ $EUID -ne 0 ]] || { echo "Run as a normal user, not root or sudo." >&2; exit 1; }

if ! systemctl --user list-unit-files >/dev/null 2>&1; then
    echo "Cannot reach your user systemd session. Log in graphically or via SSH, then retry." >&2
    exit 1
fi

# Required services: edit this list, or pass names as arguments
REQUIRED=("$@")
[[ ${#REQUIRED[@]} -gt 0 ]] || REQUIRED=(pipewire.service pipewire-pulse.service wireplumber.service)

echo "===== 1. Available user services ====="
systemctl --user list-unit-files --type=service --no-pager

echo; echo "===== 2-4. Enable and start required services ====="
declare -A result
for svc in "${REQUIRED[@]}"; do
    [[ $svc == *.service ]] || svc="$svc.service"
    echo "--- $svc"
    if ! systemctl --user list-unit-files "$svc" --no-legend 2>/dev/null | grep -q .; then
        echo "Not available on this system: skipped"; result[$svc]="NOT FOUND"; continue
    fi
    systemctl --user enable "$svc" 2>&1 | tail -2     # static units cannot be enabled; they start via dependencies
    systemctl --user start "$svc" || echo "Could not start $svc" >&2
done

echo; echo "===== 5. Verification ====="
printf '%-28s %-10s %-10s\n' "Service" "Enabled" "Active"
for svc in "${REQUIRED[@]}"; do
    [[ $svc == *.service ]] || svc="$svc.service"
    [[ ${result[$svc]} == "NOT FOUND" ]] && { printf '%-28s %s\n' "$svc" "not found"; continue; }
    printf '%-28s %-10s %-10s\n' "$svc" \
        "$(systemctl --user is-enabled "$svc" 2>/dev/null)" \
        "$(systemctl --user is-active "$svc" 2>/dev/null)"
done
echo
for svc in "${REQUIRED[@]}"; do
    [[ $svc == *.service ]] || svc="$svc.service"
    [[ ${result[$svc]} == "NOT FOUND" ]] || systemctl --user status "$svc" --no-pager -n 3
done
