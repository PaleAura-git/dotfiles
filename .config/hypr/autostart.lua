-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- Afterglow sound engine: start the Spotify web player hidden at login.
o.exec_on_start("$HOME/.local/bin/spotify-engine")  -- always Google Chrome (see the script)

-- Folio shell (ported from github.com/seg6/dotfiles): sync its colors from the theme, then start it.
o.exec_on_start("sh -c '$HOME/.local/bin/folio-sync; exec qs -c folio --no-duplicate'")

-- Desks: set up every space (Zen, Obsidian, Vim, Off, Discord, Home) and land on desk 1.
o.exec_on_start("$HOME/.local/bin/open-desks --login")

-- cliphist: clipboard history for folio's launcher (Alt + Space, then Tab).
o.exec_on_start("wl-paste --type text --watch cliphist store")
o.exec_on_start("wl-paste --type image --watch cliphist store")
