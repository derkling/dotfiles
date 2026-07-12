# AGENTS.md - Dotfiles Operational Mandates

This `$HOME` workspace is the user's personal **dotfiles** repository
(symlink-free bare Git repo at `~/.dotfiles`), organized according to
`README.md`. **Always read `README.md` before modifying packages, profiles, or
subsystems.**

## 1. Engagement & Architecture Rules

- **Layered Profile Strategy (Privacy-First)**:
    - Profiles are managed via `~/.dotfiles_profile` (e.g., `work`, `lab`);
      hostnames use the short hostname (first part of `hostname -f`).
    - Never commit private tokens, API keys, or work/host-specific settings to
      generic tracked files. Place them in untracked `*.{profile}` or
      `*.{hostname}` overrides (e.g., `~/.config/shell/vars.{profile}.sh`,
      `~/.config/git/config.{profile}`, `~/.ssh/config.d/{profile}`,
      `~/.local/bin/{profile}/`).
- **Dependency Management**:
    - Add new tools with an inline comment to `~/.config/Fedfile.system` (host
      `rpm-ostree`), `Fedfile.toolbox` (container), `Debfile`, `Pacfile`, or
      `Cargofile` (all support optional `.{hostname}` overrides), then apply
      with `make -C ~/.config bootstrap`.
- **Shell Aliases & Functions**:
    - Put shared aliases in `~/.config/shell/aliases.sh` (Bash/Zsh/Fish) and
      Fish-specific functions in `~/.config/fish/functions/`.

## 2. Management Workflow (MANDATORY)
- **Tooling**: NEVER use standard `git` commands. ALWAYS use the `config`
  alias (e.g., `config status`, `config add`, `config commit`).
- **Permissions**: This is a bare repository. Modifications happen directly in
  `$HOME` or `~/.config`.

## 3. Commit Message Standards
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

## 4. Environment Awareness (Toolbox/Atomic)
- **Detection**: Check `/run/.containerenv` or `VARIANT_ID=toolbx` in
  `/etc/os-release`.
- **Host Access**: If in a toolbox, the host rootfs is at `/run/host`.
- **Command Execution**:
    - Use `flatpak-spawn --host` for minor host-side actions (e.g.,
      `rpm-ostree status`, `systemctl` checks).
    - For system-level modifications (e.g., `rpm-ostree install`), propose the
      command to the user and ask them to run it on the host.

## 5. Subsystem Rules
- **Systemd**:
    - Never modify `/usr/lib/systemd/`. Always use user-specific drop-in
      overrides in `~/.config/systemd/user/<service>.service.d/override.conf`.
    - **Activation**: Always run `systemctl --user daemon-reload` and restart
      the service after modifying overrides.
    - **Inspection**: Use `systemctl --user cat <service>` to verify the merged
      configuration.
    - **NAS Mounts**: If an automount fails repeatedly and hits the start limit
      (`mount-start-limit-hit`), run `systemctl reset-failed` before restarting.
- **Fish Shell**:
    - Place `bind` commands *after* `fish_vi_key_bindings` in `config.fish`.
    - Use `fish -c '<command>'` for non-interactive testing.
- **Neovim**: `make -C ~/.config clean-nvim` is available for cache purging.
- **Yazi File Manager**:
    - **Naming**: Always use `[mgr]` in `yazi.toml` and `[[mgr.prepend_keymap]]`
      in `keymap.toml`. Do not use `[manager]`/`[[manager.prepend_keymap]]`.
    - **Placeholders**: Use `%h` for the hovered file path. Do not use `%f`.
    - **Quoting**: Avoid backslash-escaped double quotes (`\"`) inside `shell`
      commands in `keymap.toml`. Wrap the shell script in single quotes `'...'`
      inside the TOML double-quoted string:
      `run = "shell '...' --block"`

## 6. Diagnostic Commands
- `sanity-check`: Run the system health check tool.
- `make bootstrap`: Unified provisioning for both Fedora Atomic and Debian.
- `config diff`: Review pending changes before committing.
