---
name: fish-shell-subsystem
description: >-
  Configuration guidelines and testing practices for the Fish shell
---

# Fish Shell Subsystem Rules

- **Bindings**: Place `bind` commands *after* `fish_vi_key_bindings` in
  `config.fish`.
- **Testing**: Use `fish -c '<command>'` for non-interactive testing of Fish
  commands.
- **PATH & POSIX Integration**: Do NOT add dynamic `PATH` exports (e.g.
  `export PATH="$DIR:$PATH"`) to `~/.config/shell/vars.sh`. Fish's
  `load_posix_vars` cannot evaluate variable expansions. Use `fish_add_path`
  in `00_common.fish` for Fish and update POSIX shell files separately.
