# Tmux Cheatsheet

This is based on https://github.com/hendrikmi/dotfiles/blob/main/tmux/tmux-cheatsheet.md

## Key Commands

Start a new session

```shell
tmux new -s NewSession
```

Exit session

```shell
tmux detach
```

List sessions

```shell
tmux ls
```

Go back into session

```shell
tmux attach -t NewSession
```

Show all available options

```shell
tmux show-options -g
```

Show all available shortcuts

```shell
tmux list-keys
```

Show all available commands

```shell
tmux list-commands
```

Start fresh

```shell
tmux kill-server && rm -rf /tmp/tmux-*
```

Enable plugins

```shell
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
```

## Essential Shortcuts

- Prefix: `CTRL + a`
- Navigate splits / panes: `Prefix + Arrows` or `CTRL + h/j/k/l`
- Resize splits / panes: `Prefix + r` (mode) or `Prefix + h/j/k/l` (nudge)
- Create new tmux window: `Prefix + c`
- Navigate to window: `Alt + 1..9` or `Prefix + 1..9`
- Cycle windows: `Alt + Left/Right` (or `Prefix + n/p`)
- Toggle last window: `Alt + Tab` or `Prefix + Tab`
- Swap/Move window: `Alt + Shift + Left/Right` or `Prefix + Shift + Left/Right`
- Cycle sessions: `Alt + Up/Down` (or `Prefix + (/ )`)
- Toggle last session: `Alt + o` or `Prefix + L`
- Explore sessions / windows: `Alt + s` or `Prefix + s` or `Prefix + w`
- Rename window: `Prefix + ,`
- Rename session: `Prefix + $`
- Save sessions: `Prefix + CTRL + s`
- Detach: `Prefix + d`
- Restore session: `Prefix + CTRL + r`
- Reload config: `Prefix + Shift + r` (or `Prefix + R`)
- Install plugins: `Prefix + I`

## Session Persistence (Save & Restore)

Tmux sessions are ephemeral by default and terminate if the server is killed
or the host restarts. Session state persistence is provided by `tmux-resurrect`
and `tmux-continuum` managed via TPM (Tmux Plugin Manager).

### Plugin Activation

1. Ensure TPM is installed in `~/.config/tmux/plugins/tpm`:

```shell
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
```

2. Inside any active Tmux session, fetch and activate plugins:

```text
Prefix + I   (Ctrl+a, followed by Shift+i)
```

This clones and activates all plugins declared in `tmux.conf`.

### How tmux-resurrect Works

- Manual save: Press `Prefix + Ctrl+s`. Serializes session names, window
  order, pane split geometry, pane scrollback history, working directories,
  and running programs (e.g. Neovim) into `~/.local/share/tmux/resurrect/`.
- Manual restore: Press `Prefix + Ctrl+r`. Recreates sessions, windows,
  splits, restores working directories, and relaunches configured programs.

### How tmux-continuum Works

- Continuous background saving: Automatically triggers a save every 15 minutes
  without interrupting your workflow.
- Automatic restore on startup: If `@continuum-restore 'on'` is enabled in
  `tmux.conf`, starting Tmux automatically restores the last saved state.

### Preserved State

- Preserved: Sessions, window names/order, pane split layouts, active pane
  focus, working directories (`$PWD`), pane scrollback contents, and standard
  text editors/tools (Neovim, Vim, htop, less, man).
- Not preserved: In-memory runtime state of arbitrary transient shell
  processes (fresh shells restart in the saved directory).

## Useful Snippets

Add this to you `.zshrc` to always work in a Tmux session:

```shell
# Always work in a tmux session if Tmux is installed
if which tmux 2>&1 >/dev/null; then
  if [ $TERM != "screen-256color" ] && [  $TERM != "screen" ]; then
    tmux attach -t default || tmux new -s default; exit
  fi
fi
```
