# zia
A personal command line tool I built to make my daily work simpler. It saves my project paths, opens them in my editor with one command, creates basic frontend and django projects, plays random songs from my music folder, and opens my github page.

---

## About This Project
I work on several projects every day and I switch between them a lot. Every time I wanted to open another project in my editor, I had to press Ctrl+O and browse through folders to find it. That was slow and annoying, so I wrote this small script to save project paths once and open them with a short command.

The idea is simple: save a project name and its path, then later just run zia run <name> <editor> and it opens in a new window. No more searching for folders.

Over time I added more things to it. I got tired of creating index.html, style.css, and script.js by hand every time, so I added a start command. And since I listen to music while I work, I added a play command that picks random songs from my music folder.

The idea is simple: one small tool that does the repeated things for me.

## Features
Here is what the script can do right now:

- Save a project with a name and a path
- Remove a saved project
- List all saved projects
- Show the saved path of a project
- Open a project in Cursor or VS Code in a new window
- Start a basic frontend project (html, css, js) in a folder
- Start a basic django project with venv, Dockerfile, docker-compose, and git
- Play songs from my music folder with mpv
- Open my github page in chrome

---

## Usage
First install it once:

```
chmod +x install.sh
./install.sh
```

Then use it like this:
```
# save a project
zia add my_project ~/projects/my_project

# show saved projects
zia list

# show path of a project
zia pwd my_project

# open a project in Cursor
zia run my_project cursor

# open a project in VS Code
zia run my_project code

# remove a project
zia remove my_project

# start a basic frontend project
zia start basic frontend myapp
zia start basic frontend myapp /tmp

# start a basic django project
zia start basic django myapp
zia start basic django myapp /tmp

# play music
zia play music
zia play music -r
zia play music -rn 4
zia play music -d "/home/ziaziaei/temp/my music" -n 2

# open my github page
zia open github
```

The list of projects is saved in ~/.zia_projects and each line is name|path.

----

## How It Works
The install script makes zia.sh executable and creates a symlink in /usr/local/bin/zia, so the command works from any folder.

The script itself is a simple bash file. It reads the project list from ~/.zia_projects and uses realpath to store absolute paths, so relative paths also work when saving.

For editors, it uses cursor -n and code -n. The -n flag opens a new window and loads the given folder directly, which is the whole point of this tool.

The start command has two types. The frontend type creates a folder with index.html, css/style.css, and js/script.js, and links the css and js files inside the html. The django type creates a folder with a python venv, a base Dockerfile, a docker-compose file with postgres, a requirements file, a .gitignore, and a fresh git repo on main branch. It does not install anything inside the venv, so I can do that myself when I start working.

The play command reads all audio files from the music folder with find, so any new song I add is picked up automatically. It uses getopts so I can combine flags like -rn 4, and it plays the selected songs with mpv.

The open command just launches chrome with my github url, so I can check my profile without typing the address.
---

## Challenges I Faced

### Opening in a new window
The default cursor and code behavior sometimes reused the last window, which is exactly what I wanted to avoid. I fixed it by passing -n so a new window always opens with the given folder.

### Keeping paths absolute
At first I saved the path exactly as the user typed it. But if the user was in a different folder later, a relative path would not work anymore. I fixed this by using realpath when saving, so the stored path is always absolute.

### Replacing an old project
If I saved the same project name twice with different paths, the old line stayed in the file. I fixed it by removing the old entry before adding the new one, using grep -v and a temporary file.

### Combining flags in play music
I wanted to type something like -rn 4 and have it work. Bash getopts handles this, so I used it to read -r, -n, and -d together. I also added a small help output when no flag is given, so I remember the options.

### Calling django setup from a separate file
The django setup has a lot of steps, so I did not want to put all of it inside zia.sh. I moved it to lib/django.sh and loaded it with source. To find the lib folder even when zia is called from a symlink in /usr/local/bin, I used readlink -f to get the real path of the script, then built the lib path from it.

---

## Current Status
The script does what I need and I use it every day. I might add more features later, like tab completion for project names or a find command to search inside my projects, but for now it is stable.

---

## License
MIT License

Copyright (c) 2026 Zia Ziaei