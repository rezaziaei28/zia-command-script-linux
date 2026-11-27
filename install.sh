#!/bin/bash

# this script installs zia as a system command

# find the folder where this script lives
DIR="$(cd "$(dirname "$0")" && pwd)"

# check zia.sh is there
if [ ! -f "$DIR/zia.sh" ]; then
    echo "error: zia.sh not found next to install.sh"
    exit 1
fi

# make sure zia.sh can run
chmod +x "$DIR/zia.sh"

# create symlink in /usr/local/bin
if [ ! -d "/usr/local/bin" ]; then
    echo "error: /usr/local/bin does not exist"
    exit 1
fi

sudo ln -sf "$DIR/zia.sh" /usr/local/bin/zia

# check /usr/local/bin is in PATH
if ! echo "$PATH" | grep -q "/usr/local/bin"; then
    echo "warning: /usr/local/bin is not in your PATH"
    echo "add this to your ~/.zshrc or ~/.bashrc:"
    echo 'export PATH="/usr/local/bin:$PATH"'
fi

echo "installed. try: zia list"