#!/bin/bash
# create_dept_users.sh - create 10 departments x 10 users

if [ "$EUID" -ne 0 ]; then
    echo "Please run as root (use sudo)."
    exit 1
fi

# group name -> username prefix
declare -A depts=(
    [developers]=dev
    [testers]=test
    [devops]=ops
    [support]=sup
    [hr]=hr
    [finance]=fin
    [sales]=sales
    [marketing]=mkt
    [designers]=des
    [analysts]=ana
)

for group in "${!depts[@]}"; do
    prefix="${depts[$group]}"

    # create group if it doesn't exist
    getent group "$group" &>/dev/null || groupadd "$group"

    for i in $(seq -w 1 10); do
        username="${prefix}${i}"      # seq -w gives 01..10

        if id "$username" &>/dev/null; then
            echo "$username already exists, skipping."
            continue
        fi

        useradd -m -s /bin/bash -g "$group" "$username"
        echo "$username:Welcome@123" | chpasswd
        echo "Created $username in $group"
    done
done
