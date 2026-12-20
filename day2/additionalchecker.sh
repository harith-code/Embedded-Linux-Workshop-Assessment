#!/bin/bash
# tree_operations.sh - Day 2, Task 7: additional package management operations.
PKG=tree
BIN=/usr/bin/tree
SUDO=""; [[ $EUID -ne 0 ]] && SUDO=sudo
is_installed() { [[ $(dpkg-query -W -f='${Status}' "$PKG" 2>/dev/null) == "install ok installed" ]]; }

if ! is_installed; then
    echo "'$PKG' is not installed. Install it first (sudo apt install $PKG)." >&2
    exit 1
fi

echo "===== 1. Installed version ====="
dpkg-query -W -f='${Package} ${Version}\n' "$PKG"

echo; echo "===== 2. Package details (apt show) ====="
apt show "$PKG" 2>/dev/null

echo; echo "===== 3. Update check ====="
$SUDO apt-get update -qq
inst=$(apt-cache policy "$PKG" | awk '/Installed:/ {print $2}')
cand=$(apt-cache policy "$PKG" | awk '/Candidate:/ {print $2}')
echo "Installed: $inst   Candidate: $cand"
if [[ $inst == "$cand" ]]; then echo "No update available."
else echo "An update is available."; fi

echo; echo "===== 4. All installed files (dpkg -L) ====="
dpkg -L "$PKG"

echo; echo "===== 5. Package owning $BIN (dpkg -S) ====="
dpkg -S "$BIN"

echo; echo "===== 6. Remove the package ====="
read -rp "Remove '$PKG' now? (y/n): " ans || ans=n
case ${ans,,} in
    y|yes) $SUDO apt-get remove -y "$PKG" ;;
    *)     echo "Removal skipped. Package left installed."; exit 0 ;;
esac

echo; echo "===== 7. Verify removal ====="
if is_installed; then
    echo "FAILED: '$PKG' is still installed." >&2; exit 1
else
    echo "SUCCESS: '$PKG' is no longer installed."
    dpkg -s "$PKG" 2>&1 | head -1
    [[ -e $BIN ]] && echo "Note: $BIN still exists." || echo "$BIN has been removed."
fi
