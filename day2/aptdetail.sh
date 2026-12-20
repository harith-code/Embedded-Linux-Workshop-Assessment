#!/bin/bash
# show_tree_info.sh - Day 2, Task 3: display package information for 'tree'.
PKG=tree

# confirm the package is installed first
if [[ $(dpkg-query -W -f='${Status}' "$PKG" 2>/dev/null) != "install ok installed" ]]; then
    echo "'$PKG' is not installed. Install it first (sudo apt install $PKG)." >&2
    exit 1
fi

INFO=$(apt show "$PKG" 2>/dev/null)
field() { awk -v k="$1" 'index($0, k": ")==1 { sub(/^[^:]*: /, ""); print; exit }' <<< "$INFO"; }

echo "===== Full output of: apt show $PKG ====="
echo "$INFO"
echo
echo "===== Summary ====="
printf '%-16s: %s\n' "Package name"   "$(field Package)"
printf '%-16s: %s\n' "Version"        "$(field Version)"
printf '%-16s: %s\n' "Architecture"   "$(dpkg-query -W -f='${Architecture}' "$PKG")"
printf '%-16s: %s\n' "Maintainer"     "$(field Maintainer)"
printf '%-16s: %s\n' "Package size"   "$(field Download-Size)"
printf '%-16s: %s\n' "Installed size" "$(field Installed-Size)"
printf '%-16s: %s\n' "Description"    "$(field Description)"
printf '%-16s: %s\n' "Dependencies"   "$(field Depends)"
