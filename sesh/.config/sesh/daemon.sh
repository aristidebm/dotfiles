#!/usr/bin/env sh

container_name="tmp-postgres-1"

if [ -n "$REX_BLOCK" ]; then
  . "$(dirname "$0")/rex-layout.sh"
  rex_init_layout || exit 1

  # run neovim in the first pane
  rex_run_in "$REX_SESSION" "$REX_BLOCK" "nvim ." || exit 1

  # create two consecutive windows
  rex_add_window terminal || exit 1
  rex_add_window agent || exit 1

  # connect to backend database
  db_cmd="pgcli --dsn daemon"
  if [ "$(docker container inspect -f '{{.State.Running}}' "$container_name" 2>/dev/null)" = "false" ]; then
    db_cmd="docker start $container_name && $db_cmd"
  fi
  rex_add_window database "$db_cmd" || exit 1

  # select the first window
  rex focus -s "$REX_SESSION" 1
  exit $?
fi

# run neovim in the first pane
tmux send-keys "nvim ." Enter

# create two consecutive windows
tmux new-window
tmux new-window

# connect to backend database
tmux new-window
container_running=$(docker container inspect -f '{{.State.Running}}' "$container_name" 2>/dev/null)
if [ "$container_running" = "false" ]; then
    tmux send-keys "docker start $container_name" Enter
fi
tmux send-keys 'pgcli --dsn daemon' Enter

# select the first window
tmux select-window -t 1
