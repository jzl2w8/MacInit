# MacInit

MacInit is a pair of shell scripts that set up a new Mac in one run. They install
[Homebrew](https://brew.sh) if it is missing, update it, and then install or upgrade a
list of applications and command-line tools.

Two scripts are provided because they target different setups:

| Script | Purpose | Applications installed |
|---|---|---|
| `macapp.sh` | Developer and general-purpose setup | Teams, Zoom, Git, GitHub CLI, Claude, Claude Code, DuckDuckGo, Brave, Surfshark, Chrome, Edge, VS Code, draw.io, ChatGPT, iTerm2, Rectangle, Alt-Tab, Raycast, Stats, AppCleaner, The Unarchiver, Bartender |
| `macapp1.sh` | Work setup with Microsoft tools | Teams, Zoom, Microsoft Office, Chrome, Edge, OneDrive CLI, VS Code, draw.io, ChatGPT, iTerm2, Rectangle, Alt-Tab, Raycast, Stats, AppCleaner, The Unarchiver, Bartender |

Both scripts can be run on the same Mac. Running them again is safe: anything already
installed is upgraded rather than reinstalled.

---

## Requirements

- A Mac running a recent version of macOS, on Apple Silicon or Intel
- An **administrator account** (you will be asked for its password)
- An internet connection
- Enough free disk space for the applications. Microsoft Office is a large download.

---

## Quick start

Open **Terminal** (press `⌘ Space`, type `Terminal`, press Return). Then:

### 1. Download the scripts

Either clone the repository with Git:

```bash
git clone https://github.com/jzl2w8/MacInit.git
cd MacInit
```

or download the ZIP from GitHub, unzip it, and open Terminal in that folder.

> **Tip:** to open Terminal in a folder, right-click the folder in Finder and choose
> *New Terminal at Folder*.

### 2. Make the scripts runnable

Files downloaded from the internet are not executable by default. Give yourself
permission to run them:

```bash
chmod +x macapp.sh macapp1.sh
```

`chmod +x` adds the "execute" permission to a file. You only need to do this once per
download.

### 3. Run the script you want

```bash
./macapp.sh
```

or

```bash
./macapp1.sh
```

The `./` tells Terminal to run the script from the current folder.

### 4. Enter your password when asked

At the start the script asks for your Mac's **administrator password**. Type it and press
Return. You will not see the characters as you type; this is normal. The password is needed
for Homebrew and for some installers (Teams, Zoom and Office). The script keeps the
permission alive for the whole run, so you should not be asked again.

### 5. Wait for it to finish

The script prints each step as it goes. Some installers open their own windows or ask you
to confirm, so keep an eye on the screen until you see **SETUP COMPLETE**.

---

## What the script does

1. **Requests administrator access** once, at the start.
2. **Checks for Homebrew.** If it is missing, it installs it non-interactively.
3. **Updates Homebrew** (`brew update`).
4. **Installs or upgrades each application.** Already-installed apps are upgraded.
   If an app was copied into `/Applications` by hand, the script adopts it rather than
   failing.
5. **Installs or upgrades the command-line tools** listed in `FORMULAE`.
6. **Cleans up** old Homebrew downloads (`brew cleanup`).
7. **Prints a summary** of what succeeded and what failed.

### Applications and tools

The lists are at the top of each script.

- `APPS` lists Homebrew **casks**. These are macOS applications.
- `FORMULAE` lists Homebrew **formulae**. These are command-line tools.

Git, GitHub CLI and OneDrive CLI are formulae, not casks. This is why they appear in
`FORMULAE` rather than `APPS`.

---

## Logs

Every run writes a detailed log to your home folder:

```
~/mac_setup_YYYYMMDD_HHMMSS.log
```

To open the most recent log:

```bash
open "$(ls -t ~/mac_setup_*.log | head -1)"
```

If something fails, the summary names the item and the log holds the full error message.

---

## Customising the lists

Open a script in any text editor (TextEdit in plain-text mode, VS Code, or `nano`).
Find the list you want to change and add or remove a name, one per line.

```bash
APPS=(
  microsoft-teams
  zoom
  ...
)
```

To find the correct name for an application, search Homebrew:

```bash
brew search --casks <name>
```

or check its details:

```bash
brew info --cask <name>
```

Use a cask name for `APPS` and a formula name for `FORMULAE`. If `brew info --cask`
reports "No Cask with this name exists", try `brew info <name>` without `--cask`.

---

## Troubleshooting

| Problem | What to do |
|---|---|
| `Permission denied` when running `./macapp.sh` | Run `chmod +x macapp.sh` (see step 2). |
| `command not found: ./macapp.sh` or `No such file or directory` | Check you are in the right folder with `pwd` and `ls`. |
| Homebrew install stops or asks to install Command Line Tools | Run `xcode-select --install`, wait for it to finish, then run the script again. |
| The script seems stuck at a password prompt | Look for the `Password:` prompt in the Terminal window and type your administrator password. |
| An app is listed under *Failed apps* | Open the log file (see above) and search for the app name. Re-run the script after fixing the cause. |
| An app you installed by hand is not recognised | The script uses `--adopt`, which only works if the installed copy matches the cask version. If it still fails, remove the app from `/Applications` and run the script again. |
| Microsoft Office or Teams asks you to sign in | This is expected. Sign in with your work account when the app opens. |

---

## Security notes

- The scripts ask for your administrator password. Only run them on a Mac you own or are
  authorised to change.
- The scripts download and run the official Homebrew installer from `raw.githubusercontent.com`.
- Review the lists before running, so you know exactly what will be installed.

---

## Contributing

Pull requests and issues are welcome. Please keep each script self-contained and test any
change on a Mac before opening a pull request.
