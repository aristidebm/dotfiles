#!/usr/bin/env sh
# Shared helpers for sesh startup layouts on Rex.
# Source from a startup script running inside a Rex terminal.

rex_init_layout() {
  REX_SESSION=$(rex whoami --json | sed -n 's/.*"session_id": *"\([^"]*\)".*/\1/p')
  REX_CWD=$PWD
  [ -n "$REX_SESSION" ] || return 1
}

rex_block_from_json() {
  tr -d '\n' | sed -n 's/.*"block_ids": *\[ *"\([^"]*\)".*/\1/p'
}

rex_run_in() {
  rex send -s "$1" -b "$2" --submit "$3"
}

# Create a named window in REX_SESSION and optionally submit a command to it.
rex_add_window() {
  name=$1
  cmd=$2
  out=$(rex window new -s "$REX_SESSION" -c "$REX_CWD" --focus=false "$name" --json) || return 1
  block=$(printf '%s' "$out" | rex_block_from_json)
  if [ -n "$cmd" ] && [ -n "$block" ]; then
    rex_run_in "$REX_SESSION" "$block" "$cmd" || return 1
  fi
}
