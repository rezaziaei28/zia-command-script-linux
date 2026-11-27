#!/bin/bash

# where project list is saved
PROJECTS_FILE="$HOME/.zia_projects"

# create the file if it is not there yet
touch "$PROJECTS_FILE"

# show help
usage() {
    echo "usage:"
}

case "$1" in

    *)
        usage
        ;;
esac
