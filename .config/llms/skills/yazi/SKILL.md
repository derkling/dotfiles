---
name: yazi-subsystem
description: >-
  Configuration syntax guidelines for Yazi file manager keymaps and options
---

# Yazi File Manager Subsystem Rules

- **Naming**: Always use `[mgr]` in `yazi.toml` and `[[mgr.prepend_keymap]]` in
  `keymap.toml`. Do not use `[manager]`/`[[manager.prepend_keymap]]`.
- **Placeholders**: Use `%h` for the hovered file path. Do not use `%f`.
- **Quoting**: Avoid backslash-escaped double quotes (`\"`) inside `shell`
  commands in `keymap.toml`. Wrap the shell script in single quotes `'...'`
  inside the TOML double-quoted string:
  `run = "shell '...' --block"`
