-- Rex keybindings mirroring ~/.config/tmux/tmux.conf (tmux-style).
-- Reload after changes: rex config reload
-- Validate:             rex config check

-- Send prefix through to the terminal (tmux: bind C-b send-prefix equivalent)
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Ctrl+[ is Escape in other terminals
rex.bind("ctrl+[", "pane.send_key", { key = "escape" })

-- Windows / tabs (tmux: c, n, p, &, ,, 0-9)
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>shift+7", "client.tab.close") -- & (US layout)
rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>1", "client.tab.goto", { index = 1 })
rex.bind("ctrl+b>2", "client.tab.goto", { index = 2 })
rex.bind("ctrl+b>3", "client.tab.goto", { index = 3 })
rex.bind("ctrl+b>4", "client.tab.goto", { index = 4 })
rex.bind("ctrl+b>5", "client.tab.goto", { index = 5 })
rex.bind("ctrl+b>6", "client.tab.goto", { index = 6 })
rex.bind("ctrl+b>7", "client.tab.goto", { index = 7 })
rex.bind("ctrl+b>8", "client.tab.goto", { index = 8 })
rex.bind("ctrl+b>9", "client.tab.goto", { index = 9 })

-- Panes / splits (tmux: %, ", z, x, o, ;, arrows, hjkl)
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" }) -- %
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })  -- "
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>o", "pane.focus_next")
rex.bind("ctrl+b>;", "pane.focus_previous") -- tmux last-pane

rex.bind("ctrl+b>left",  "pane.focus", { direction = "left" })
rex.bind("ctrl+b>right", "pane.focus", { direction = "right" })
rex.bind("ctrl+b>up",    "pane.focus", { direction = "up" })
rex.bind("ctrl+b>down",  "pane.focus", { direction = "down" })

rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })

-- Copy/paste (tmux: [ copy-mode, ] paste-buffer)
-- rex.bind("ctrl+b>[", "pane.copy_mode") -- specific to rex rune
rex.bind("ctrl+b>[", "pane.copy_mode.enter") -- specific to rexia
rex.bind("ctrl+b>]", "pane.paste")

-- Pane resize (tmux: Ctrl+arrow / Alt+arrow repeatable resize; Rex uses pane.resize)
rex.bind("ctrl+b>ctrl+left",  "pane.resize", { direction = "left" })
rex.bind("ctrl+b>ctrl+right", "pane.resize", { direction = "right" })
rex.bind("ctrl+b>ctrl+up",    "pane.resize", { direction = "up" })
rex.bind("ctrl+b>ctrl+down",  "pane.resize", { direction = "down" })

-- Swap/rearrange panes (tmux: { and })
rex.bind("ctrl+b>shift+[", "pane.move", { direction = "left" })  -- {
rex.bind("ctrl+b>shift+]", "pane.move", { direction = "right" }) -- }

-- Break pane into its own tab (tmux: !)
rex.bind("ctrl+b>shift+1", "pane.move_to_new_tab") -- ! (US layout)

-- Sessions (tmux: s choose session, $ rename session)
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>shift+4", "session.rename") -- $

-- Keep the original fzf picker (Ctrl+P / Ctrl+N work as usual) in a Rex window.
-- The switch targets Rexia explicitly: Rexia has no 1.5 s typing guard, so it
-- accepts session.select immediately after the picker closes. No sleep needed.
rex.action{
  name = "sesh_picker",
  title = "Sesh Session Picker",
  category = "Sessions",
  run = function(ctx, args)
    rex.session.new_window{
      window_label = "sesh",
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = {
          command = {
            "/run/current-system/sw/bin/zsh", "-lc",
            [[
export PATH=/etc/profiles/per-user/aristide/bin:/run/current-system/sw/bin:/usr/local/bin:/usr/bin:/bin:/run/wrappers/bin:$PATH
export SESH_REX_CLIENT=rexia
target=$(sesh list --icons | fzf --no-sort --ansi --border-label ' sesh ' --prompt '⚡  ') || exit
[ -n "$target" ] || exit
sesh connect "$target"
]],
          },
        },
      },
    }
  end,
}

-- Same binding as before; tmux uses `bind e run -b "sesh connect ..."` (fzf).
rex.bind("ctrl+b>e", "sesh_picker")
