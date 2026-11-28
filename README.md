# dotfiles

Omarchy rice with the folio Quickshell shell (ported from [seg6/dotfiles](https://github.com/seg6/dotfiles)).

`./sync` copies the live config **into** this repo (live → repo). It never installs anything; the tracked paths are listed in it.

## Installing on a fresh Omarchy

1. Copy the tracked files into `~` (same paths as in this repo) and make sure `~/.local/bin/*` are executable.
2. Install the extra packages: `sudo pacman -S --needed cliphist kitty` and `yay -S zen-browser-bin`
3. Make kitty the default terminal and Zen the default browser: `omarchy default terminal kitty`, `omarchy default browser zen`
   (open Zen once so it creates its profile).
4. Apply the theme: `omarchy theme set folio`. Its hooks run `folio-sync` (folio's `colors.json`, `who.json`, `page.png`),
   `zen-folio-sync` (Zen's userChrome/userContent) and `obsidian-folio-sync` (Obsidian vaults). Restart Zen afterwards.
5. Stop Omarchy's own shell from drawing over folio:
   - `.config/omarchy/shell.json` already disables the `omarchy.background`, `omarchy.dock` and `omarchy.notifications` plugins.
   - Hide Omarchy's bar with `omarchy toggle bar on` (state lives in `~/.local/state/omarchy/toggles/bar-off`, which is not tracked here). Disabling the `omarchy.bar` plugin has no effect.
   - `omarchy restart shell`

Omarchy's shell keeps running for idle, lock, OSD, menus and polkit. Check with `hyprctl layers`: only `folio*` layers should be visible.
