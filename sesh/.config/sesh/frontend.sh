#!/usr/bin/env sh

agent_cmd=$1

if test -z "$agent_cmd"; then
  agent_cmd="opencode"
fi

if [ -n "$REX_BLOCK" ]; then
  . "$(dirname "$0")/rex-layout.sh"
  rex_init_layout || exit 1

  # run neovim in the first pane
  rex_run_in "$REX_SESSION" "$REX_BLOCK" "nvim ." || exit 1

  # create a shell window and an agent window
  rex_add_window terminal || exit 1
  rex_add_window agent "$agent_cmd" || exit 1

  # select the first window
  rex focus -s "$REX_SESSION" 1
  exit $?
fi

# run neovim in the first pane
tmux send-keys "nvim ." Enter

# create two consecutive windows
tmux new-window

tmux new-window
tmux send-keys "$agent_cmd" Enter

# select the first window
tmux select-window -t 1
