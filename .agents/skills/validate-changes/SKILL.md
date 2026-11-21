---
name: validate-changes
description: Run the safe, non-destructive checks (lint, syntax check) after changing the playbook. Use before finishing any change.
---

# Validate changes

Never run `mac/bin/apply.sh` or `mac/bin/bootstrap.sh`, and never use `sudo`. They modify the host and need a human.

From `mac/`:

1. Install roles if `mac/roles/` is missing:
   `ansible-galaxy install -r requirements.yml`
2. Syntax check:
   `ansible-playbook -i "localhost," -c local main.yml --syntax-check`
3. Lint (config in `mac/.ansible-lint`):
   `ansible-lint`
4. For shell scripts in `mac/bin/`: `shellcheck bin/*.sh` if available.
5. `git diff` and review: only intended files changed, no secrets, `mac/config.yml` untouched.

If a tool is not installed, say so in your report instead of installing it system-wide. `--check` mode is unreliable here because many tasks use `shell:`. Treat it as informational only, and only when the user asks.

Report which checks ran, which were skipped, and any failures with their output.
