#!/bin/bash
# listening_services.sh - Day 3, Task 3: identify services accepting network connections (ss).
SUDO=""; [[ $EUID -ne 0 ]] && SUDO=sudo
command -v ss >/dev/null || { echo "ss not found (install iproute2)" >&2; exit 1; }
CSV=listening_services.csv

classify() {   # $1 = process name
    case $1 in
        sshd)                                   echo "Required if remote login is used" ;;
        systemd-resolve*)                       echo "Required (local DNS resolver)" ;;
        NetworkManager|dhclient|systemd-network*) echo "Required (network configuration)" ;;
        cupsd|cups-browsed)                     echo "Not required unless printing" ;;
        avahi-daemon)                           echo "Not required (network discovery)" ;;
        "")                                     echo "Review: process not identified" ;;
        *)                                      echo "Review: decide per application" ;;
    esac
}

rows=$($SUDO ss -H -tulnp | while read -r proto state rq sq local peer proc; do
    port=${local##*:}; addr=${local%:*}
    pname=$(sed -n 's/.*(("\([^"]*\)".*/\1/p' <<< "$proc")
    svc=$(getent services "$port/$proto" | awk '{print $1}')
    case $addr in 127.*|"[::1]") scope="local only" ;; *) scope="all interfaces" ;; esac
    echo "$port|${proto^^}|${svc:-unknown}|${pname:-not identified}|$scope|$(classify "$pname")"
done | sort -t'|' -k1,1n -k2,2 -u)

[[ -n $rows ]] || { echo "No listening services found."; exit 0; }

echo "port,protocol,service,process,scope,required" > "$CSV"
printf '%-6s %-5s %-14s %-18s %-15s %s\n' Port Proto Service Process Scope "Required?"
while IFS='|' read -r port proto svc pname scope req; do
    printf '%-6s %-5s %-14s %-18s %-15s %s\n' "$port" "$proto" "$svc" "$pname" "$scope" "$req"
    echo "$port,$proto,$svc,$pname,$scope,\"$req\"" >> "$CSV"
done <<< "$rows"
echo; echo "Saved to $CSV"
