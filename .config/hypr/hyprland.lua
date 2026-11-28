-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false
--
-- Disable Omarchy's default touchpad gestures. Add your own in hypr/input.lua.
-- omarchy_default_gestures = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Frosted-glass blur behind see-through windows (e.g. the Kitty terminal).
-- Lives here (after the toggles) so a toggle that turns blur off can't override it.
hl.config({
  decoration = {
    blur = {
      enabled = true,
      size = 6,
      passes = 3,
      new_optimizations = true,
      xray = false,
      noise = 0.01,
      vibrancy = 0.2,
      popups = true,
    },
  },
})

-- Smaller floating btop (Super + B). Default floating size is 875x600.
-- Matches the tag too, so it is applied after the stock floating-window size rule.
o.window({ tag = "floating-window", class = "org.omarchy.btop" }, { size = { 700, 460 } })

-- Size of the fastfetch / About window (Super + U), fitted to the vine logo.
o.window("org.omarchy.about", { size = { 780, 540 } })

-- ─── Showcase layout (Super + J, see ~/.local/bin/showcase) ───────────────────
-- Each pane is a Kitty window with class "showcase-<name>", floated on workspace 9.
-- The script sizes and places them to fit whatever monitor it opens on.
o.window("showcase-.*", { float = true, workspace = "9" })

-- Afterglow sound engine: the Spotify web player (Chrome web app) lives on a
-- hidden special workspace. Peek at it with Super + Shift + Alt + M.
o.window("chrome-open.spotify.com__-Default", { workspace = "special:afterglow silent" })

-- The desk panes are kitty windows with their own classes, which Omarchy's terminal
-- tag (default/hypr/apps/terminals.lua) doesn't match. Tag them, so Alt + C / V paste
-- the terminal way (Ctrl + Shift + C / V) and they look like the other terminals.
o.window("(home-term|home-fetch|notes-term|notes-term-2|code-term|code-editor|code-git|code-contrib|fun-menu|showcase-.*)",
  { tag = "+terminal" })

-- Home desk (~/.local/bin/home-desk): Afterglow over fastfetch on the left, kitty on the right (50/50), desk 1.
-- Afterglow keeps Omarchy's app id, so Super + M focuses this pane.
o.window("home-fetch", { workspace = "1" })
o.window("home-term", { workspace = "1" })
o.window("org.omarchy.afterglow", { workspace = "1" })

-- Browser desk: Zen lives on desk 2 (Super + Shift + B opens it there).
o.window("zen", { workspace = "2" })

-- Obsidian desk (Super + Shift + O, ~/.local/bin/notes-desk): Obsidian, folio-clock and folio-gif live on desk 3.
o.window("md.obsidian.Obsidian", { workspace = "3" })
o.window("notes-term", { workspace = "3" })
o.window("notes-term-2", { workspace = "3" })

-- Coding desk (Super + E, ~/.local/bin/code-desk): Neovim and its terminal live on desk 4.
o.window("code-editor", { workspace = "4" })
o.window("code-term", { workspace = "4" })
o.window("code-git", { workspace = "4" })
o.window("code-contrib", { workspace = "4" })

-- Entertainment desk (Super + N, ~/.local/bin/fun-desk): the platform menu and
-- YouTube, Netflix, Reddit and local videos (mpv) live on desk 5.
o.window("fun-menu", { workspace = "5" })
o.window("fun-local", { workspace = "5" })
o.window("chrome-youtube.com__-Default", { workspace = "5" })
o.window("chrome-www.netflix.com__-Default", { workspace = "5" })
o.window("chrome-www.reddit.com__-Default", { workspace = "5" })

-- Discord desk (Super + D, ~/.local/bin/discord-desk): Discord lives on desk 6.
o.window("chrome-discord.com__channels_@me-Default", { workspace = "6" })

-- Games desk: Steam and everything it launches live on desk 7.
-- Games run through Proton get the class steam_app_<id>; gamescope wraps a game when used.
o.window("steam", { workspace = "7" })
-- Omarchy floats every Steam window at 1100x700 (default/hypr/apps/steam.lua). Tile the
-- main window so it fills the desk; Friends List and dialogs still float.
o.window({ class = "^steam$", title = "^Steam$" }, { float = false })
o.window("steam_app_.*", { workspace = "7" })
o.window("gamescope", { workspace = "7" })
