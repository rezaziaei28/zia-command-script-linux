#!/bin/bash

# where project list is saved
PROJECTS_FILE="$HOME/.zia_projects"

# create the file if it is not there yet
touch "$PROJECTS_FILE"

# show help
usage() {
    echo "usage:"
    echo "  zia add <name> <path>        # save a project"
    echo "  zia remove <name>            # delete a project"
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

    remove)
        # zia remove <name>
        if [ -z "$2" ]; then
            echo "error: usage: zia remove <name>"
            exit 1
        fi

        name="$2"

        if ! grep -q "^$name|" "$PROJECTS_FILE"; then
            echo "error: '$name' not found"
            exit 1
        fi

        grep -v "^$name|" "$PROJECTS_FILE" > "$PROJECTS_FILE.tmp"
        mv "$PROJECTS_FILE.tmp" "$PROJECTS_FILE"
        echo "removed '$name'"
        ;;
    *)
        usage
        ;;
esac
