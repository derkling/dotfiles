# Agent Instructions

## Discovery of Custom Agents and Skills
- Always discover and load all custom agent definitions under
  `~/.config/llms/agents/` and custom skills under `~/.config/llms/skills/`.
- At the start of every task or conversation, you must read all agent definition
  files in `~/.config/llms/agents/` (e.g. `config-maintainer.md`) and dynamically
  define them using the `define_subagent` tool.
- All custom skills registered in `skills.json` (including `git-config-management`,
  `systemd-subsystem`, `fish-shell-subsystem`, `neovim-subsystem`, and
  `yazi-subsystem`) must always be loaded and their rules strictly applied when
  editing relevant configuration files or executing subsystem commands.
