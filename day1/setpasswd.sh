#!/bin/bash
# set_passwords.sh - Task 3: unique random password for every user. Run with sudo.
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }
command -v openssl >/dev/null || { echo "openssl is not installed" >&2; exit 1; }

umask 077
CRED=/root/initial_credentials.csv
: > "$CRED" && chmod 600 "$CRED" || exit 1      # root-only file

PREFIXES="dev test ops sup hr fin sales mkt des ana"
declare -A used
ok=0; failed=0

for p in $PREFIXES; do
    for n in $(seq -w 1 10); do
        user="$p$n"
        id "$user" &>/dev/null || { echo "Missing user: $user" >&2; failed=$((failed+1)); continue; }

        # generate a password that no other user has received
        while true; do
            pass=$(openssl rand -base64 12) || { pass=""; break; }
            [[ -z ${used[$pass]+x} ]] && break
        done
        [[ -n $pass ]] || { echo "FAILED openssl for $user" >&2; failed=$((failed+1)); continue; }

        # set it and store it; the password is never printed
        if printf '%s:%s\n' "$user" "$pass" | chpasswd &&
           printf '%s,%s\n' "$user" "$pass" >> "$CRED"; then
            used[$pass]=1; ok=$((ok+1))
        else
            echo "FAILED to set password for $user" >&2; failed=$((failed+1))
        fi
    done
done
unset pass used
echo "Passwords set: $ok  Failed: $failed"
[[ $failed -eq 0 ]]
