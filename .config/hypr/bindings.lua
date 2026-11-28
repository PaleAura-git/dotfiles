-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })

-- ─────────────────────────────────────────────────────────────────────────────
-- PC keyboard: Super (the Windows key) = window-manager shortcuts (Omarchy defaults).
--               Alt = copy / paste / cut / select all, plus the folio keys.
-- Moving/resizing with Super + left/right drag is Omarchy's default SUPER + drag.
-- ─────────────────────────────────────────────────────────────────────────────

-- Super + Q opens the terminal (was: close window; Super + W still closes).
o.rebind("SUPER + Q", "Terminal", o.launch_terminal())
-- Super + C closes the window (was: universal copy, which moves to Alt + C below).
o.rebind("SUPER + C", "Close window", hl.dsp.window.close())
-- Super + B opens btop in a floating window (or focuses it if already open).
o.bind("SUPER + B", "Activity (btop)", { tui = "btop" })

-- Alt + C / V / X / A: copy, paste, cut, select all (Omarchy's "universal"
-- clipboard: in terminals copy/paste become Ctrl+Shift+C/V automatically).
local function send_once(mods, key)
  return function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  end
end

local function in_terminal()
  local window = hl.get_active_window()
  for _, tag in ipairs((window and window.tags) or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      return true
    end
  end
  return false
end

o.bind("ALT + C", "Copy", function()
  if in_terminal() then send_once("CTRL SHIFT", "C")() else send_once("CTRL", "C")() end
end)
-- o.universal_paste isn't defined in this Omarchy version, so paste inline.
o.bind("ALT + V", "Paste", function()
  if in_terminal() then send_once("CTRL SHIFT", "V")() else send_once("CTRL", "V")() end
end)
o.bind("ALT + X", "Cut", send_once("CTRL", "X"))
o.bind("ALT + A", "Select all", send_once("CTRL", "A"))

-- Super + L opens fastfetch (Omarchy's About window) in a small floating window.
-- Press Escape to close (other keys are ignored).
o.rebind("SUPER + L", "Fastfetch", "$HOME/.local/bin/fastfetch-window")

-- Less-used defaults moved from J / K / L up to the top letter row,
-- leaving J and K free and L for fastfetch.
hl.unbind("SUPER + J")
hl.unbind("SUPER + K")
hl.unbind("SUPER + ALT + L")
o.bind("SUPER + U", "Toggle window split", hl.dsp.layout("togglesplit"))      -- was Super + J
o.bind("SUPER + Y", "Keybindings", "omarchy-menu-keybindings")                -- was Super + K
o.bind("SUPER + R", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")              -- was Super + L
o.bind("SUPER + ALT + R", "Cycle workspace layout back", "omarchy-hyprland-workspace-layout-toggle back") -- was Super + Alt + L

-- Super + J: showcase layout. Opens fastfetch, afterglow and lazyvim in fixed spots
-- on workspace 9; press again to close them all.
o.bind("SUPER + J", "Showcase layout", "$HOME/.local/bin/showcase")

-- Music: Super + M opens Afterglow (own Spotify TUI, ~/Projects/Afterglow-DSP), or focuses it.
-- Minimize moves from Super + M to Super + Shift + M (replacing the old Spotify web app key).
o.rebind("SUPER + M", "Afterglow", { tui = "afterglow", focus = true })
o.rebind("SUPER + SHIFT + M", "Minimize window to the dock", "omarchy-hyprland-window-minimize")

-- Super + Shift + Alt + M: peek at the hidden Spotify web player (Afterglow's sound engine).
o.rebind("SUPER + SHIFT + ALT + M", "Spotify engine (peek)", hl.dsp.workspace.toggle_special("afterglow"))

-- Alt + Space: folio launcher (search apps, windows, clipboard, quick commands).
-- Replaces Omarchy's dictation toggle here; Superwhisper stays on Ctrl + Alt + Space.
o.rebind("ALT + SPACE", "Folio launcher", "qs ipc -c folio call shell launcher")

-- Alt + /: folio key cheatsheet.
o.bind("ALT + SLASH", "Folio key sheet", "qs ipc -c folio call shell keys")

-- Alt + H J K L ; : pick folio's desktop page view on an empty desk
-- (orbit, dial, numeral, plate, words). Non-consuming: on desks with windows
-- the app still gets the Alt key.
for key, view in pairs({ H = "orbit", J = "dial", K = "numeral", L = "plate", semicolon = "words" }) do
  o.bind("ALT + " .. key, "Folio page: " .. view, "$HOME/.local/bin/folio-view " .. view, { non_consuming = true })
end

-- Super + Ctrl + L: folio lock screen (falls back to Omarchy's lock if folio isn't running).
-- Idle and suspend still lock with Omarchy's lock.
o.rebind("SUPER + CTRL + L", "Lock system", "$HOME/.local/bin/folio-lock")

-- Super + Shift + O: Obsidian desk — Obsidian + clock + ASCII GIF on desk 3 (~/.local/bin/notes-desk).
-- (was: Omarchy's plain Obsidian launcher)
o.rebind("SUPER + SHIFT + O", "Obsidian desk", "$HOME/.local/bin/notes-desk")

-- Super + E: coding desk — Neovim + a terminal on desk 4 (~/.local/bin/code-desk).
o.bind("SUPER + E", "Coding desk", "$HOME/.local/bin/code-desk")

-- Super + N: entertainment desk — platform menu + YouTube / Netflix / Reddit / local on desk 5
-- (~/.local/bin/fun-desk).
o.bind("SUPER + N", "Entertainment desk", "$HOME/.local/bin/fun-desk")

-- Super + D: Discord desk — go to desk 6, opening Discord if needed (~/.local/bin/discord-desk).
o.bind("SUPER + D", "Discord desk", "$HOME/.local/bin/discord-desk")
