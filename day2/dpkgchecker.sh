#!/bin/bash
# list_tree_files.sh - Day 2, Task 5: list package contents with dpkg -L.
PKG=tree

if [[ $(dpkg-query -W -f='${Status}' "$PKG" 2>/dev/null) != "install ok installed" ]]; then
    echo "'$PKG' is not installed. Install it first (sudo apt install $PKG)." >&2
    exit 1
fi

FILES=$(dpkg -L "$PKG")

echo "===== All files installed by $PKG (dpkg -L $PKG) ====="
echo "$FILES"
echo "Total entries: $(wc -l <<< "$FILES")"

echo
echo "===== Executable file(s) ====="
while read -r f; do
    [[ -f $f && -x $f ]] && ls -l "$f"
done <<< "$FILES"

echo
echo "===== Documentation directory ====="
grep -E "^/usr/share/doc/[^/]+$" <<< "$FILES"

echo
echo "===== Manual page(s) ====="
grep -E "^/usr/share/man/.+\.[0-9]" <<< "$FILES"
