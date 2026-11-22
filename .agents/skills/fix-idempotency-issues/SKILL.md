---
name: fix-idempotency-issues
description: Audit and fix idempotency problems in Ansible tasks and shell scripts. Use when asked to clean up or review existing automation.
---

# Fix idempotency issues

Fix one problem at a time, validate each (see `validate-changes`), and keep diffs small. Never run the playbook to test; reason about re-runs instead.

Look for these patterns in `mac/tasks/` and `mac/bin/`:

- **`>>` appends or `echo` into files**: use `lineinfile` (with `regexp` and `create: true`).
- **`shell:` where `command:` works**: switch to `command:` and avoid shell quoting problems.
- **Tasks that always report "changed"**: add `changed_when`, `creates:` or a `when` guard (for example, check state with a read-only `command` first).
- **`ignore_errors` or `grep ... || echo` tricks**: use `failed_when: false` and inspect `rc`/`stdout` instead.
- **`local_action`**: unnecessary here, since the play runs on localhost.
- **Shell script bugs**: check with `bash -n` (and `shellcheck` if available), especially parameter expansions such as `${2:-default}`.
- **Config pointing at missing files** (for example an `inventory` path in `mac/ansible.cfg`).

Record any problem you cannot fix in the "Known issues" section of `AGENTS.md`.
