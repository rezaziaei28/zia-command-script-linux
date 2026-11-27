# zia
A small command line tool for switching between projects and opening them in VS Code or Cursor without going through file menus.

---

## About This Project
I work on several projects every day and I switch between them a lot. Every time I wanted to open another project in my editor, I had to press Ctrl+O and browse through folders to find it. That was slow and annoying, so I wrote this small script to save project paths once and open them with a short command.

The idea is simple: save a project name and its path, then later just run zia run <name> <editor> and it opens in a new window. No more searching for folders.

## Features
Here is what the script can do right now:

- Save a project with a name and a path
- Remove a saved project
- List all saved projects
- Show the saved path of a project
- Open a project in Cursor or VS Code in a new window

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
```

The list of projects is saved in ~/.zia_projects and each line is name|path.

----

## How It Works
The install script makes zia.sh executable and creates a symlink in /usr/local/bin/zia, so the command works from any folder.

The script itself is a simple bash file. It reads the project list from ~/.zia_projects and uses realpath to store absolute paths, so relative paths also work when saving.

For editors, it uses cursor -n and code -n. The -n flag opens a new window and loads the given folder directly, which is the whole point of this tool.

---

## Challenges I Faced

### Keeping paths absolute
At first I saved the path exactly as the user typed it. But if the user was in a different folder later, a relative path would not work anymore. I fixed this by using realpath when saving, so the stored path is always absolute.

### Replacing an old project
If I saved the same project name twice with different paths, the old line stayed in the file. I fixed it by removing the old entry before adding the new one, using grep -v and a temporary file.

### Opening in a new window
The default cursor and code behavior sometimes reused the last window, which is exactly what I wanted to avoid. I fixed it by passing -n so a new window always opens with the given folder.

### Current Status
The script does what I need and I use it every day. I might add more features later, like tab completion for project names or a default editor option, but for now it is stable.

---

## License
MIT License

Copyright (c) 2026 Zia Ziaei