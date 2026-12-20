#!/bin/bash
# owner_tree.sh - Day 2, Task 6: package ownership of /usr/bin/tree using dpkg -S.
FILE=/usr/bin/tree

echo "===== Verify the executable exists ====="
if [[ -e $FILE ]]; then
    ls -l "$FILE"
    [[ -x $FILE ]] && echo "OK: $FILE exists and is executable."
else
    echo "ERROR: $FILE does not exist." >&2
    exit 1
fi

echo
echo "===== Package ownership (dpkg -S $FILE) ====="
if owner=$(dpkg -S "$FILE" 2>/dev/null); then
    echo "$owner"
    echo "Owning package: ${owner%%:*}"
else
    echo "No installed package owns $FILE." >&2
    exit 1
fi
