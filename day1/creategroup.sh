#!/bin/bash
# create_groups.sh - Task 1: create department groups. Run with sudo.
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

GROUPS_LIST="developers testers devops support hr finance sales marketing designers analysts"
created=0; existing=0; failed=0

for g in $GROUPS_LIST; do
    if getent group "$g" >/dev/null; then
        echo "Exists:  $g"; existing=$((existing+1))
    elif groupadd "$g"; then
        echo "Created: $g"; created=$((created+1))
    else
        echo "FAILED:  $g" >&2; failed=$((failed+1))
    fi
done

echo "Created: $created  Already existed: $existing  Failed: $failed"
getent group $GROUPS_LIST      # verification
[[ $failed -eq 0 ]]
