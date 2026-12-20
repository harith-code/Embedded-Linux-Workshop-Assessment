#!/bin/bash

PKG=tree
export LC_ALL=C

POLICY=$(apt-cache policy "$PKG" 2>/dev/null)
[[ -n $POLICY ]] || { echo "No policy information for '$PKG'." >&2; exit 1; }

installed=$(awk '/^  Installed:/ {print $2}' <<< "$POLICY")
candidate=$(awk '/^  Candidate:/ {print $2}' <<< "$POLICY")


pin=$(awk '/^ \*\*\* / {print $3; exit}' <<< "$POLICY")
repo=$(awk '/^ \*\*\* /{f=1; next} f && /^        [0-9]+ /{ if ($0 !~ /dpkg\/status/) {sub(/^ +[0-9]+ /,""); print; exit} } f && /^     [0-9]/{exit}' <<< "$POLICY")
pkgprio=$(apt show "$PKG" 2>/dev/null | awk '/^Priority:/ {print $2; exit}')

echo "===== apt policy $PKG ====="
echo "$POLICY"
echo
echo "===== Summary ====="
printf '%-22s: %s\n' "Installed version"   "${installed:-unknown}"
printf '%-22s: %s\n' "Candidate version"   "${candidate:-unknown}"
printf '%-22s: %s\n' "Repository"          "${repo:-N/A (not installed from a repository)}"
printf '%-22s: %s\n' "Pin priority"        "${pin:-N/A}"
printf '%-22s: %s\n' "Package priority"    "${pkgprio:-N/A}"
echo
if [[ $installed == "(none)" ]]; then
    echo "Result: '$PKG' is not installed; APT would install version $candidate."
elif [[ $installed == "$candidate" ]]; then
    echo "Result: installed and candidate versions are the same - '$PKG' is up to date."
else
    echo "Result: a newer version ($candidate) is available. Update with: sudo apt install --only-upgrade $PKG"
fi
