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
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

## Essential Shortcuts

- Prefix: `CTRL + a`
- Create new tmux window: `Prefix + c`
- Navigate to window: `Alt + 1..9` or `Prefix + 1..9`
- Cycle windows: `Alt + Left/Right` or `Prefix + Left/Right` (or `Prefix + n/p`)
- Toggle last window: `Alt + Tab` or `Prefix + Tab`
- Swap/Move window: `Alt + Shift + Left/Right` or `Prefix + Shift + Left/Right`
- Cycle sessions: `Alt + Up/Down` or `Prefix + Up/Down`
- Toggle last session: `Alt + o` or `Prefix + L`
- Explore sessions / windows: `Alt + s` or `Prefix + s` or `Prefix + w`
- Rename window: `Prefix + ,`
- Rename session: `Prefix + $`
- Save sessions: `Prefix + CTRL + s`
- Detach: `Prefix + d`
- Restore session: `Prefix + CTRL + r`
- Install plugins: `Prefix + I`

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
