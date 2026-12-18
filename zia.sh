#!/bin/bash

# where project list is saved
PROJECTS_FILE="$HOME/.zia_projects"

# create the file if it is not there yet
touch "$PROJECTS_FILE"

# show help
usage() {
    echo "usage:"
    echo "  zia add <name> <path>                 # save a project"
    echo "  zia remove <name>                     # delete a project"
    echo "  zia list                              # show all projects"
    echo "  zia pwd <name>                        # show project path"
    echo "  zia run <name> <editor>               # open project in editor"
    echo "  zia start <name> [path]               # start a basic project"
    echo "  zia play music                        # play random songs"
    echo "  zia open github                       # open my github page"
    echo ""
    echo "editors: cursor, code, vim, nano, and... "
}

# get project path by name
get_path() {
    grep "^$1|" "$PROJECTS_FILE" | cut -d'|' -f2
}

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$SCRIPT_DIR/lib/django.sh"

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
    list)
        # zia list
        if [ ! -s "$PROJECTS_FILE" ]; then
            echo "no projects saved"
            exit 0
        fi

        echo "saved projects:"
        while IFS='|' read -r name path; do
            echo "  $name -> $path"
        done < "$PROJECTS_FILE"
        ;;
    pwd)
        # zia pwd <name>
        if [ -z "$2" ]; then
            echo "error: usage: zia pwd <name>"
            exit 1
        fi

        path=$(get_path "$2")

        if [ -z "$path" ]; then
            echo "error: '$2' not found"
            exit 1
        fi

        echo "$path"
        ;;
    run)
        # zia run <name> <editor>
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "error: usage: zia run <name> <editor>"
            exit 1
        fi

        name="$2"
        editor="$3"
        path=$(get_path "$name")

        if [ -z "$path" ]; then
            echo "error: '$name' not found"
            exit 1
        fi

        if [ ! -d "$path" ]; then
            echo "error: '$path' is gone"
            exit 1
        fi

        case "$editor" in
            cursor) cursor -n "$path" ;;
            code)   code -n "$path" ;;
            vim)    vim "$path" ;;
            nano)   nano "$path" ;;
            *)
                echo "error: unknown editor '$editor'"
                exit 1
                ;;
        esac

        echo "opened '$name' in $editor"
        ;;

    start)
        # zia start <type> <subtype> <name> [path]
        if [ -z "$2" ]; then
            echo "what do you want to start?"
            echo "  zia start basic frontend <name> [path]     # basic frontend project"
            echo "  zia start basic django <name> [path]       # basic django project"
            exit 1
        fi

        type="$2"
        subtype="$3"
        name="$4"

        if [ -z "$name" ]; then
            echo "error: usage: zia start <type> <subtype> <name> [path]"
            exit 1
        fi

        if [ -n "$5" ]; then
            base="$5"
        else
            base="."
        fi

        dir="$base/$name"

        if [ -d "$dir" ]; then
            echo "error: '$dir' already exists"
            exit 1
        fi

        case "$type-$subtype" in
        basic-frontend)
            mkdir -p "$dir/css" "$dir/js"

            cat > "$dir/index.html" <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Document</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <h1>Hello</h1>
    <script src="js/script.js"></script>
</body>
</html>
EOF

            touch "$dir/css/style.css"
            touch "$dir/js/script.js"

            echo "created '$dir' with index.html, css/style.css, js/script.js"
            ;;
        basic-django)
            create_django "$name" "$base"
            ;;
        *)
            echo "error: unknown type '$type $subtype'"
            echo "try: basic frontend, basic django"
            exit 1
            ;;
        esac
        ;;

    play)
        # zia play music add -f <name> <path>   # save favorite
        # zia play music [-f] [-r] [-a] [-n N] [-d DIR]   # play
        shift 2

        music_dir="$HOME/temp/my music"
        MUSIC_FILE="$HOME/.zia_music"

        # subcommand: add -f <name> <path>
        if [ "$1" = "add" ]; then
            shift
            if [ "$1" != "-f" ]; then
                echo "error: usage: zia play music add -f <name> <path>"
                exit 1
            fi
            shift
            if [ -z "$1" ] || [ -z "$2" ]; then
                echo "error: usage: zia play music add -f <name> <path>"
                exit 1
            fi

            fav_name="$1"
            fav_path=$(realpath "$2" 2>/dev/null)

            if [ -z "$fav_path" ] || [ ! -e "$fav_path" ]; then
                echo "error: '$2' does not exist"
                exit 1
            fi

            touch "$MUSIC_FILE"
            grep -v "^$fav_name|" "$MUSIC_FILE" > "$MUSIC_FILE.tmp"
            mv "$MUSIC_FILE.tmp" "$MUSIC_FILE"
            echo "$fav_name|$fav_path" >> "$MUSIC_FILE"

            echo "saved favorite '$fav_name' -> $fav_path"
            exit 0
        fi

        if [ $# -eq 0 ]; then
            echo "options:"
            echo "  -r                       # play random songs"
            echo "  -a                       # play all songs"
            echo "  -f                       # play favorites"
            echo "  -n <number>              # how many songs to play"
            echo "  -d <dir>                 # music folder (default: ~/temp/my music)"
            echo ""
            echo "subcommand:"
            echo "  add -f <name> <path>     # save a favorite"
            exit 0
        fi

        random_mode=false
        play_all=false
        favorite_mode=false
        number=1

        while getopts "arfn:d:" opt; do
            case "$opt" in
                r) random_mode=true ;;
                a) play_all=true ;;
                f) favorite_mode=true ;;
                n) number="$OPTARG" ;;
                d) music_dir="$OPTARG" ;;
                *)
                    echo "error: unknown option"
                    exit 1
                    ;;
            esac
        done

        if [ "$favorite_mode" = true ]; then
            if [ ! -s "$MUSIC_FILE" ]; then
                echo "error: no favorites saved"
                exit 1
            fi
            mapfile -t all_songs < <(cut -d'|' -f2 "$MUSIC_FILE")
        else
            if [ ! -d "$music_dir" ]; then
                echo "error: '$music_dir' is not a folder"
                exit 1
            fi
            mapfile -t all_songs < <(find "$music_dir" -maxdepth 1 -type f \( -iname "*.mp3" -o -iname "*.mp4" -o -iname "*.m4a" -o -iname "*.flac" \) | sort)
        fi

        if [ ${#all_songs[@]} -eq 0 ]; then
            echo "error: no songs found"
            exit 1
        fi

        if [ "$play_all" = true ]; then
            selected=$(printf "%s\n" "${all_songs[@]}")
        elif [ "$random_mode" = true ]; then
            selected=$(printf "%s\n" "${all_songs[@]}" | shuf -n "$number")
        else
            # pick first song, repeat it `number` times
            first_song="${all_songs[0]}"
            selected=""
            for ((i=0; i<number; i++)); do
                selected+="$first_song"$'\n'
            done
        fi

        while IFS= read -r song; do
            [ -z "$song" ] && continue
            mpv --no-video "$song"
        done <<< "$selected"
        ;;
        
	open)
        # zia open github
        if [ "$2" != "github" ]; then
            echo "error: usage: zia open github"
            exit 1
        fi

        google-chrome "https://github.com/rezaziaei28" &
        echo "opened github page in chrome"
        ;;    
    *)
        usage
        ;;
esac
