#!/bin/bash
# check_tree.sh - Day 2, Task 1: check whether 'tree' is installed.
PKG=tree

if [[ $(dpkg-query -W -f='${Status}' "$PKG" 2>/dev/null) == "install ok installed" ]]; then
    echo "The package '$PKG' is already installed (version $(dpkg-query -W -f='${Version}' "$PKG"))."
    exit 0
fi

echo "NOTICE for administrator: the package '$PKG' is NOT installed."
while true; do
    read -rp "Do you want to install it now? (y/n): " ans || ans=n
    case ${ans,,} in
        y|yes) sudo apt-get install -y "$PKG" && echo "Installation successful." \
                 || { echo "Installation failed." >&2; exit 1; }
               break ;;
        n|no)  echo "Installation cancelled. No changes were made."; break ;;
        *)     echo "Please type y or n." ;;
    esac
done
