#!/bin/bash
# disable_services.sh - Day 3, Task 2: disable unnecessary system services.
# Usage: ./disable_services.sh [unit ...]   (default: a list of common optional services)
SUDO=""; [[ $EUID -ne 0 ]] && SUDO=sudo

# Never touch these (needed for login, networking and logging)
PROTECTED=" ssh.service sshd.service NetworkManager.service systemd-networkd.service systemd-resolved.service dbus.service cron.service rsyslog.service systemd-logind.service ufw.service "

declare -A WHY=(
  [cups.service]="printing service"          [cups.socket]="printing socket (restarts cups)"
  [cups.path]="printing path trigger"        [cups-browsed.service]="network printer discovery"
  [avahi-daemon.service]="mDNS/network discovery" [avahi-daemon.socket]="mDNS socket (restarts avahi)"
  [bluetooth.service]="Bluetooth support"    [ModemManager.service]="mobile broadband modems"
)

CANDIDATES=("$@")
[[ ${#CANDIDATES[@]} -gt 0 ]] || CANDIDATES=(cups.service cups.socket cups.path cups-browsed.service avahi-daemon.service avahi-daemon.socket bluetooth.service ModemManager.service)

exists() { systemctl list-unit-files "$1" --no-legend 2>/dev/null | grep -q .; }

echo "===== 1. Installed system service unit files ====="
systemctl list-unit-files --type=service --no-pager
echo

echo "===== 2. Services identified as not required (found on this system) ====="
found=()
for u in "${CANDIDATES[@]}"; do
    [[ $u == *.* ]] || u="$u.service"
    if [[ $PROTECTED == *" $u "* ]]; then echo "REFUSED (protected): $u"; continue; fi
    if exists "$u"; then found+=("$u"); echo "$u  - ${WHY[$u]:-optional service}"
    else echo "$u  - not installed, skipped"; fi
done
[[ ${#found[@]} -gt 0 ]] || { echo "Nothing to disable."; exit 0; }

echo; echo "===== 3. Current status ====="
printf '%-28s %-10s %-10s\n' "Unit" "Enabled" "Active"
for u in "${found[@]}"; do
    printf '%-28s %-10s %-10s\n' "$u" "$(systemctl is-enabled "$u" 2>/dev/null)" "$(systemctl is-active "$u" 2>/dev/null)"
done

echo; echo "===== 4-5. Disable and stop (asks first) ====="
chosen=()
for u in "${found[@]}"; do
    read -rp "Disable and stop $u? (y/n): " ans || ans=n
    if [[ ${ans,,} == y || ${ans,,} == yes ]]; then
        $SUDO systemctl disable --now "$u" && chosen+=("$u") || echo "Failed: $u" >&2
    else
        echo "Skipped $u"
    fi
done

echo; echo "===== 6. Verification ====="
printf '%-28s %-10s %-10s %s\n' "Unit" "Enabled" "Active" "Result"
for u in "${chosen[@]}"; do
    en=$(systemctl is-enabled "$u" 2>/dev/null); act=$(systemctl is-active "$u" 2>/dev/null)
    if [[ $en == disabled || $en == masked ]] && [[ $act == inactive ]]; then r=PASS
    else r="CHECK (static units have no install section)"; fi
    printf '%-28s %-10s %-10s %s\n' "$u" "$en" "$act" "$r"
done
