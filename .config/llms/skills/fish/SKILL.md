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
