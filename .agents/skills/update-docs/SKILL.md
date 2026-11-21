---
name: update-docs
description: Keep README.md, mac/README.md and AGENTS.md accurate against the real repo layout and commands. Use after structural changes or when docs look stale.
---

# Update docs

1. List the real layout (`ls mac mac/bin mac/tasks mac/vars`) and read `mac/bin/*.sh` for the actual commands.
2. Compare with `README.md`. Known stale references: `ansible_dev_mac.yml`, `ansible_mac.yml`, `bin/mac/bootstrap`. The real files are `mac/main.yml`, `mac/bin/bootstrap.sh` and `mac/bin/apply.sh`.
3. Fix `README.md` so the setup instructions match: the bootstrap one-liner, re-running with `mac/bin/apply.sh`, and where local overrides (`mac/config.yml`) go.
4. Make sure `AGENTS.md` matches too: layout, commands, tags, skills table, and the Known issues list (remove items that have been fixed).
5. Every path or command you mention must exist. Verify with `ls`/`grep`.
6. Keep wording tool-neutral: no references to a specific AI vendor or product.
