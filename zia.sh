#!/bin/bash

# where project list is saved
PROJECTS_FILE="$HOME/.zia_projects"

# create the file if it is not there yet
touch "$PROJECTS_FILE"

# show help
usage() {
    echo "usage:"
    echo "  zia add <name> <path>        # save a project"
}

case "$1" in
    add)
        # zia add <name> <path>
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "error: usage: zia add <name> <path>"
            exit 1
        fi

        name="$2"
        path=$(realpath "$3" 2>/dev/null)

        if [ -z "$path" ] || [ ! -d "$path" ]; then
            echo "error: '$3' is not a folder"
            exit 1
        fi

        # drop old entry with same name
        grep -v "^$name|" "$PROJECTS_FILE" > "$PROJECTS_FILE.tmp"
        mv "$PROJECTS_FILE.tmp" "$PROJECTS_FILE"

        echo "$name|$path" >> "$PROJECTS_FILE"
        echo "saved '$name' -> $path"
        ;;  
    *)
        usage
        ;;
esac
