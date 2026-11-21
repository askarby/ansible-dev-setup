---
name: fix-idempotency-issues
description: Fix the known idempotency and script bugs listed in AGENTS.md. Use only when asked to clean up existing issues.
---

# Fix known issues

Fix one at a time, validate each (see `validate-changes`), and keep diffs small. Never run the playbook to test; reason about re-runs instead.

1. **`mac/tasks/homebrew-post-install.yml`**: replace `>>` appends with `lineinfile` (`create: true`, exact `line:`), so repeated runs do not duplicate lines.
2. **`mac/tasks/asdf-plugin-install.yml`**:
   - Make `asdf plugin add` safe on re-run (check `asdf plugin list` first, or use `failed_when` on the "already added" message with `changed_when`).
   - Replace the `grep ... || echo 'not installed'` and `ignore_errors` with `failed_when: false` plus a `rc` check.
   - Replace `gsed` + `echo >>` on `~/.tool-versions` with `lineinfile` using `regexp: '^{{ item.name }} '`.
3. **`mac/tasks/stow.yml`, `install-zsh.yml`, `extra-packages.yml`**: add `changed_when`/`creates:` to `shell` tasks. Replace `local_action: command which zsh` with a `stat` on `/opt/homebrew/bin/zsh`.
4. **`mac/bin/_util.sh`**: fix `local MESSAGE"${2:=...}"` to `local MESSAGE="${2:-...}"`.
5. **`mac/bin/bootstrap.sh`**: point the dotfiles pull's `--git-dir` at the local checkout (`$DOTFILES_STOW/.git`), not the repo URL.
6. **`mac/ansible.cfg`**: remove the `inventory = inventory` line, or add the file. `apply.sh` passes `-i "localhost,"` explicitly.

After each fix, update the "Known issues" list in `AGENTS.md`.
