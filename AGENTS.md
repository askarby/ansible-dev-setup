# AGENTS.md

Guidance for any AI coding agent or LLM-based tool working in this repository.

## What this repo is

An Ansible playbook that sets up a developer machine. It targets **macOS on Apple Silicon only** and is based on [geerlingguy/mac-dev-playbook](https://github.com/geerlingguy/mac-dev-playbook). It is designed to be re-run to add software later, so everything must be idempotent. There is no Linux target, no inventory file, and no CI.

## Layout

```
mac/
  main.yml              the only playbook (single play, runs on localhost)
  ansible.cfg
  requirements.yml      Galaxy roles (installed into mac/roles/, gitignored)
  .ansible-lint
  bin/                  bootstrap.sh, apply.sh, _util.sh, _config.sh
  tasks/                task files, imported/included from main.yml
  vars/*.config.yml     declarative config: homebrew, asdf, npm, nerdfonts, dock/flags
  config.yml            optional local overrides (gitignored, never commit)
.agents/skills/         task-specific instructions for agents (see below)
```

Most changes only need an edit in `mac/vars/`. Prefer that over new tasks.

## Commands

Run from `mac/` unless stated otherwise.

| Purpose | Command |
|---|---|
| Install Galaxy roles | `ansible-galaxy install -r requirements.yml` |
| Lint | `ansible-lint` |
| Syntax check | `ansible-playbook -i "localhost," -c local main.yml --syntax-check` |
| First-time setup (human only) | `mac/bin/bootstrap.sh` |
| Apply (human only) | `mac/bin/apply.sh` (runs `ansible-playbook -i "localhost," -c local main.yml --ask-become-pass`) |

Tags: `homebrew`, `install-zsh`, `stow`, `asdf`, `extra-packages`, `nerdfonts`, `dock`, `post`. Use `--tags` to run a subset.

## Conventions

- Vars files are named `<topic>.config.yml`; task files are kebab-case.
- YAML starts with `---` and uses 2-space indentation. Task names are sentence case.
- Tags are written as lists, one per concern: `tags: ['stow']`.
- Feature toggles are booleans in `vars/default.config.yml`, used with `when:`.
- Use `lookup('env', 'HOME')` for home-directory paths. Homebrew lives in `/opt/homebrew`.
- Node and Java are managed by asdf, and global npm packages install through the asdf-managed Node.
- Dotfiles come from a separate repo (`~/.dotfiles`) and are linked with GNU stow.
- Do not edit `mac/roles/`. It is fetched from Galaxy and gitignored.

## Rules for agents

- **Never run `bootstrap.sh` or `apply.sh`, and never use `sudo`.** They change the host machine and prompt for a password. Validate with the safe checks above and leave applying to a human.
- Never commit secrets or `mac/config.yml`.
- New tasks must be idempotent: use `creates:`, `changed_when`, or `stat` plus `when`. Avoid appending to files with `>>` unguarded.
- Avoid adding new `curl | sh` steps.
- Keep changes minimal and match the existing style. Do not reformat unrelated code.
- Keep `README.md` and this file accurate when you change layout or commands.

## Known issues (do not copy these patterns)

- `tasks/homebrew-post-install.yml` appends with `>>` and duplicates lines on every run.
- `tasks/asdf-plugin-install.yml` and `tasks/stow.yml` use raw `shell:` without `changed_when`, and the asdf file uses `ignore_errors` plus a `grep ... || echo` check.
- `mac/bin/_util.sh` has a typo: `local MESSAGE"${2:=...}"` is missing an `=`.
- `mac/bin/bootstrap.sh` pulls dotfiles with `--git-dir` pointing at the repo URL instead of the checkout.
- `mac/ansible.cfg` sets `inventory = inventory`, a file that does not exist.
- The top-level `README.md` refers to stale file names (`ansible_dev_mac.yml`, `bin/mac/bootstrap`).

## Git

Single `main` branch. Commit messages are short; optional conventional prefixes (`feat:`, `fix:`) are used.

## Skills

Task-specific instructions live in `.agents/skills/<name>/SKILL.md`. Read the matching one before starting.

| Skill | Use when |
|---|---|
| `add-homebrew-package` | adding a formula, cask or tap |
| `add-asdf-plugin` | adding a language/tool runtime via asdf |
| `add-npm-package` | adding a global npm package |
| `add-ansible-task` | adding new automation that vars cannot express |
| `validate-changes` | checking your work before finishing |
| `fix-idempotency-issues` | fixing the known issues listed above |
| `update-docs` | syncing README / AGENTS.md with reality |
