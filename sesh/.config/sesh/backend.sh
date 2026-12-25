#!/usr/bin/env sh

agent_cmd=$1

if test -z "$agent_cmd"; then
  agent_cmd="opencode"
fi

if [ -n "$REX_BLOCK" ]; then
  . "$(dirname "$0")/rex-layout.sh"
  rex_init_layout || exit 1

  # run neovim in the first window pane
  rex_run_in "$REX_SESSION" "$REX_BLOCK" "nvim ." || exit 1

  # create three more windows: shell, agent, database
  rex_add_window terminal || exit 1
  rex_add_window agent "$agent_cmd" || exit 1
  rex_add_window database "make dbshell" || exit 1

  # go back to the editor
  rex focus -s "$REX_SESSION" 1
  exit $?
fi

# run neovim in the first window pane
tmux send-keys "nvim ." Enter

# create two consecutive windows
tmux new-window

tmux new-window
tmux send-keys "$agent_cmd" Enter

# create a window that contains a shell to interact with the database
tmux new-window
tmux send-keys "make dbshell" Enter

# Go back to the editor
tmux select-window -t 1
