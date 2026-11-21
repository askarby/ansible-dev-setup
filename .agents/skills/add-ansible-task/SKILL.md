---
name: add-ansible-task
description: Add new automation (a task file wired into main.yml) when a vars-only change cannot express it. Use for new setup steps such as configuring a tool or macOS setting.
---

# Add an Ansible task

First check whether a vars change (see the other `add-*` skills) is enough.

1. Create `mac/tasks/<kebab-case-name>.yml`:

   ```yaml
   ---
   - name: Check whether the thing is already set up
     stat:
       path: "{{ lookup('env', 'HOME') }}/.example"
     register: example_result

   - name: Set up the thing
     command: example-tool setup
     args:
       creates: "{{ lookup('env', 'HOME') }}/.example"
     when: not example_result.stat.exists
   ```

2. Wire it into `mac/main.yml` under `tasks:`, following the existing entries:

   ```yaml
   - import_tasks: tasks/<name>.yml
     when: configure_<name>   # only if optional
     tags: ['<name>']
   ```

3. If optional, add `configure_<name>: true` to `mac/vars/default.config.yml`. If it needs data, add `mac/vars/<topic>.config.yml` and list it in `vars_files` in `main.yml`.
4. Run the `validate-changes` skill.

Idempotency checklist:
- Re-running changes nothing the second time.
- `shell`/`command` tasks have `creates:`, `changed_when`, or a `when` guard.
- File edits use `lineinfile`/`blockinfile`, not `>>`.
- No `ignore_errors` to hide failures; use `failed_when`.
- Prefer modules over shell, and no new `curl | sh`.
- Paths use `lookup('env', 'HOME')`; Homebrew binaries live in `/opt/homebrew/bin`.
- Single tag per concern, written as a list.
