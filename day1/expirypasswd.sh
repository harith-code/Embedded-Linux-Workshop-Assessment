#!/bin/bash
# force_change.sh - Task 4: force a password change at first login. Run with sudo.
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

PREFIXES="dev test ops sup hr fin sales mkt des ana"
ok=0; failed=0

for p in $PREFIXES; do
    for n in $(seq -w 1 10); do
        user="$p$n"
        id "$user" &>/dev/null || { echo "Missing user: $user" >&2; failed=$((failed+1)); continue; }
        if chage -d 0 -M 90 -W 7 "$user"; then
            ok=$((ok+1))
        else
            echo "FAILED chage for $user" >&2; failed=$((failed+1))
        fi
    done
done
echo "Configured: $ok  Failed: $failed"
[[ $failed -eq 0 ]]
