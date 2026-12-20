#!/bin/bash
# verify_report.sh - verify the onboarding setup and write a report. Run with sudo.
[[ $EUID -eq 0 ]] || { echo "Run as root: sudo $0" >&2; exit 1; }

REPORT=/root/verification_report.txt
DEPTS="developers:dev testers:test devops:ops support:sup hr:hr
finance:fin sales:sales marketing:mkt designers:des analysts:ana"
SHELL_REQ=/bin/bash

g_ok=0; u_ok=0; cnt_ok=0; pg_ok=0; home_ok=0; sh_ok=0; pw_ok=0; exp_ok=0
fails=()

for entry in $DEPTS; do
    group=${entry%:*}; prefix=${entry#*:}
    gid=$(getent group "$group" | cut -d: -f3)
    if [[ -z $gid ]]; then
        fails+=("Group missing: $group"); continue
    fi
    g_ok=$((g_ok+1))

    count=$(getent passwd | awk -F: -v g="$gid" '$4==g' | wc -l)
    if [[ $count -eq 10 ]]; then cnt_ok=$((cnt_ok+1))
    else fails+=("Group $group has $count members (expected 10)"); fi

    for n in $(seq -w 1 10); do
        u="$prefix$n"
        if ! getent passwd "$u" >/dev/null; then fails+=("User missing: $u"); continue; fi
        u_ok=$((u_ok+1))
        IFS=: read -r _ _ _ ugid _ home shell < <(getent passwd "$u")

        [[ $ugid == "$gid" ]] && pg_ok=$((pg_ok+1)) || fails+=("$u: wrong primary group ($(id -gn "$u"), expected $group)")
        [[ -d $home ]] && home_ok=$((home_ok+1)) || fails+=("$u: home directory missing ($home)")
        [[ $shell == "$SHELL_REQ" ]] && sh_ok=$((sh_ok+1)) || fails+=("$u: shell is $shell (expected $SHELL_REQ)")

        status=$(passwd -S "$u" 2>/dev/null | awk '{print $2}')
        [[ $status == P ]] && pw_ok=$((pw_ok+1)) || fails+=("$u: password status is '$status' (expected P)")

        last=$(getent shadow "$u" | cut -d: -f3)
        [[ $last == 0 ]] && exp_ok=$((exp_ok+1)) || fails+=("$u: not set to change password at first login")
    done
done

res() { [[ $2 -eq $3 ]] && echo "PASS" || echo "FAIL"; }
{
    echo "ONBOARDING VERIFICATION REPORT  -  $(date '+%F %T')"
    echo "=================================================================="
    printf '%-52s %-9s %s\n' "Check" "Result" "Found"
    printf '%-52s %-9s %s\n' "All 10 groups exist"                    "$(res x $g_ok 10)"    "$g_ok/10"
    printf '%-52s %-9s %s\n' "All 100 users exist"                    "$(res x $u_ok 100)"   "$u_ok/100"
    printf '%-52s %-9s %s\n' "Each group has exactly 10 users"        "$(res x $cnt_ok 10)"  "$cnt_ok/10 groups"
    printf '%-52s %-9s %s\n' "Correct primary group for each user"    "$(res x $pg_ok 100)"  "$pg_ok/100"
    printf '%-52s %-9s %s\n' "Home directory exists for each user"    "$(res x $home_ok 100)" "$home_ok/100"
    printf '%-52s %-9s %s\n' "Login shell is $SHELL_REQ"              "$(res x $sh_ok 100)"  "$sh_ok/100"
    printf '%-52s %-9s %s\n' "Valid password status (P)"              "$(res x $pw_ok 100)"  "$pw_ok/100"
    printf '%-52s %-9s %s\n' "Must change password at first login"    "$(res x $exp_ok 100)" "$exp_ok/100"
    echo "------------------------------------------------------------------"
    if [[ ${#fails[@]} -eq 0 ]]; then echo "OVERALL: PASS - no problems found"
    else echo "OVERALL: FAIL - ${#fails[@]} problem(s):"; printf '  - %s\n' "${fails[@]}"; fi
} | tee "$REPORT"
chmod 600 "$REPORT"
echo "Report saved to $REPORT"
[[ ${#fails[@]} -eq 0 ]]
