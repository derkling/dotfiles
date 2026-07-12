---
name: systemd-subsystem
description: >-
  Operational rules for managing Systemd user-services and NAS mounts
---

# Systemd Subsystem Rules

- **Overrides**: Never modify `/usr/lib/systemd/`. Always use user-specific
  drop-in overrides in
  `~/.config/systemd/user/<service>.service.d/override.conf`.
- **Activation**: Always run `systemctl --user daemon-reload` and restart the
  service after modifying overrides.
- **Inspection**: Use `systemctl --user cat <service>` to verify the merged
  configuration.
- **NAS Mounts**: If an automount fails repeatedly and hits the start limit
  (`mount-start-limit-hit`), run `systemctl reset-failed` before restarting.
