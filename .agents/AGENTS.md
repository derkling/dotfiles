# Agent Instructions

## Discovery of Custom Agents and Skills
- Always look for custom agent definitions under `~/.config/llms/agents/` and
  custom skills under `~/.config/llms/skills/`.
- If a task involves maintaining or configuring dotfiles or subsystems, check
  `~/.config/llms/agents/config-maintainer.md` (or other agent files in that
  directory). You must read their system prompts and dynamically define them
  using the `define_subagent` tool before invoking them.
- Custom skills registered in `skills.json` (such as `git-config-management`,
  `systemd-subsystem`, `fish-shell-subsystem`, `neovim-subsystem`, and
  `yazi-subsystem`) are automatically loaded. Leverage their rules when
  editing relevant configuration files or running subsystem commands.
