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
  bin/                  bootstrap.sh, apply.sh, _util.sh, _config.sh (all shell variables
                        live only in _config.sh; bootstrap.sh downloads and sources it)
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
| Apply (human only) | `mac/bin/apply.sh` (asks for the sudo password once, exposes it to sudo via a temporary `SUDO_ASKPASS` helper, then runs `ansible-playbook -i "localhost," -c local main.yml --extra-vars @<private vars file with ansible_become_password>`) |

Tags: `homebrew`, `install-zsh`, `asdf`, `cli-tools`, `dotfiles`, `extra-packages`, `nerdfonts`, `dock`, `post`. Use `--tags` to run a subset.

## Conventions

- Vars files are named `<topic>.config.yml`; task files are kebab-case.
- YAML starts with `---` and uses 2-space indentation. Task names are sentence case.
- Tags are written as lists, one per concern: `tags: ['asdf']`.
- Feature toggles are booleans in `vars/default.config.yml`, used with `when:`.
- `tasks/homebrew-pre-install.yml` (a `pre_tasks` entry, toggle `check_homebrew_compatibility`) drops formulae/casks whose macOS requirement the host does not meet, using `brew info --json=v2`. Set `homebrew_fail_on_incompatible: true` to fail instead of skip.
- Use `lookup('env', 'HOME')` for home-directory paths. Homebrew lives in `/opt/homebrew`.
- Node and Java are managed by asdf, and global npm packages install through the asdf-managed Node.
- Do not edit `mac/roles/`. It is fetched from Galaxy and gitignored.

## Rules for agents

- **Never run `bootstrap.sh` or `apply.sh`, and never use `sudo`.** They change the host machine and prompt for a password. Validate with the safe checks above and leave applying to a human.
- Never commit secrets or `mac/config.yml`.
- New tasks must be idempotent: use `creates:`, `changed_when`, or `stat` plus `when`. Use `lineinfile` rather than `>>` appends.
- Avoid adding new `curl | sh` steps.
- Keep changes minimal and match the existing style. Do not reformat unrelated code.
- Keep `README.md` and this file accurate when you change layout or commands.

## Known issues

None currently tracked. When you find one, list it here and remove it when fixed.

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
| `fix-idempotency-issues` | auditing tasks for idempotency problems |
| `update-docs` | syncing README / AGENTS.md with reality |
