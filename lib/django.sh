#!/bin/bash

# create a basic django project
create_django() {
    name="$1"
    base="$2"
    dir="$base/$name"

    if [ -d "$dir" ]; then
        echo "error: '$dir' already exists"
        return 1
    fi

    mkdir -p "$dir"
    cd "$dir" || return 1

    python3 -m venv venv

    echo "created '$dir' with venv"
}
