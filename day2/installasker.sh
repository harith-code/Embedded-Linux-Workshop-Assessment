#!/bin/bash
# install_tree.sh - Day 2, Task 2: ask for confirmation, install, verify.
PKG=tree
SUDO=""; [[ $EUID -ne 0 ]] && SUDO=sudo

is_installed() { [[ $(dpkg-query -W -f='${Status}' "$PKG" 2>/dev/null) == "install ok installed" ]]; }

if is_installed; then
    echo "'$PKG' is already installed. Nothing to do."
    exit 0
fi

echo "NOTICE: the package '$PKG' is not installed."
attempts=0
while true; do
    read -rp "Install '$PKG' now? (y/n): " ans || { echo; echo "No input received. Installation cancelled."; exit 1; }
    case ${ans,,} in
        y|yes) break ;;
        n|no)  echo "Installation cancelled by the administrator."; exit 0 ;;
        *)     attempts=$((attempts+1))
               echo "Invalid input '$ans'. Please type y or n."
               if [[ $attempts -ge 3 ]]; then
                   echo "Too many invalid answers. Installation cancelled."; exit 1
               fi ;;
    esac
done

$SUDO apt-get update -qq && $SUDO apt-get install -y "$PKG"

# verification
if is_installed; then
    echo "SUCCESS: '$PKG' is installed (version $(dpkg-query -W -f='${Version}' "$PKG"))."
    command -v "$PKG" && "$PKG" --version
else
    echo "FAILED: '$PKG' was not installed correctly." >&2
    exit 1
fi
