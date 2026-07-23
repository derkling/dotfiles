---
name: git-config-management
description: >-
  Rules and workflow guidelines for managing dotfiles using the git config
  alias
---

# Git & Config Management

## 1. Management Workflow
- **Tooling**: NEVER use standard `git` commands. ALWAYS use the `config`
  alias (e.g., `config status`, `config add`, `config commit`).
- **Permissions**: This is a bare repository. Modifications happen directly in
  `$HOME` or `~/.config`.

## 2. Commit Message Standards
- **Format**: Reflow all messages to 78 characters.
- **Structure**: [Prefix] Descriptive subject line, followed by an empty line,
  and a detailed imperative changelog.
- **Tone**: Use imperative tone (e.g., "Add feature" not "Added feature").
- **Prefixes**: Use bracketed prefixes based on the component: `[Shell]`,
  `[Fish]`, `[Sway]`, `[NVim]`, `[Config]`, `[SSH]`, `[Docs]`.
- **Work-Related Changes**:
  - **Format**: Use the `[Work:Subject] Title` format for the first line.
  - **Privacy**: These commits MUST NOT be pushed to public remotes (e.g.,
    GitHub). The `config` alias enforces this.
- **Architectural Rationale**: When committing changes to shell path
  configurations, explicitly detail in the changelog why specific shell files
  were modified (e.g. Fish list semantics vs POSIX string exports).

## 3. Diagnostic Commands
- `sanity-check`: Run the system health check tool.
- `make bootstrap`: Unified provisioning for both Fedora Atomic and Debian.
- `config diff`: Review pending changes before committing.
