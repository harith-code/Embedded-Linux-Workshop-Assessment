#!/bin/bash
# optimize_services.sh - Day 3, Task 4: review cups, cron and atd.
SUDO=""; [[ $EUID -ne 0 ]] && SUDO=sudo

installed() { systemctl list-unit-files "$1" --no-legend 2>/dev/null | grep -q .; }
status()    { printf '  %-14s enabled=%-10s active=%s\n' "$1" "$(systemctl is-enabled "$1" 2>/dev/null)" "$(systemctl is-active "$1" 2>/dev/null)"; }
ask()       { local a; read -rp "$1 (y/n): " a || a=n; [[ ${a,,} == y || ${a,,} == yes ]]; }
disable_units() { for u in "$@"; do installed "$u" && $SUDO systemctl disable --now "$u"; done; }

declare -A DECISION

echo "################ cups.service (printer management) ################"
if ! installed cups.service; then
    echo "Installed : no"; DECISION[cups]="not installed"
else
    echo "Installed : yes"; echo "Status before:"; status cups.service
    command -v lpstat >/dev/null && { echo "Configured printers:"; lpstat -p 2>&1 | sed 's/^/  /'; }
    if ask "Is printing required on this machine?"; then
        DECISION[cups]="KEEP - printing is required"
    else
        disable_units cups.service cups.socket cups.path cups-browsed.service
        DECISION[cups]="DISABLED - printing not required"
    fi
fi

echo; echo "################ cron.service (scheduled tasks) ################"
if ! installed cron.service; then
    echo "Installed : no"; DECISION[cron]="not installed"
else
    echo "Installed : yes"; echo "Status before:"; status cron.service
    n_sys=0
    for f in /etc/crontab /etc/cron.d/*; do
        [[ -f $f ]] && n_sys=$((n_sys + $(grep -Evc '^\s*(#|$)|^[A-Za-z_]+=' "$f")))
    done
    n_usr=$($SUDO ls /var/spool/cron/crontabs 2>/dev/null | wc -l)
    n_per=$(find /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly -type f ! -name .placeholder 2>/dev/null | wc -l)
    echo "Scheduled work found: $n_sys system entries, $n_usr user crontabs, $n_per periodic scripts"
    if (( n_sys + n_usr + n_per > 0 )); then
        DECISION[cron]="KEEP - scheduled jobs exist (system maintenance such as log rotation relies on cron)"
    else
        DECISION[cron]="KEEP - no jobs found, but cron is kept as a safe default"
    fi
fi

echo; echo "################ atd.service (one-time scheduled tasks) ################"
if ! installed atd.service; then
    echo "Installed : no"; DECISION[atd]="not installed"
else
    echo "Installed : yes"; echo "Status before:"; status atd.service
    pending=0; command -v atq >/dev/null && pending=$($SUDO atq 2>/dev/null | wc -l)
    echo "Pending one-time jobs (atq): $pending"
    if [[ $pending -gt 0 ]]; then
        DECISION[atd]="KEEP - $pending pending job(s)"
    elif ask "No pending 'at' jobs. Disable atd?"; then
        disable_units atd.service
        DECISION[atd]="DISABLED - not required"
    else
        DECISION[atd]="KEEP - administrator choice"
    fi
fi

echo; echo "################ Final status ################"
for s in cups cron atd; do
    echo "$s: ${DECISION[$s]}"
    installed "$s.service" && status "$s.service"
dones
