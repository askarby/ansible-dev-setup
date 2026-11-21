---
name: add-asdf-plugin
description: Add a language or tool runtime managed by asdf (for example Node, Java, Python). Use when asked to add or bump a runtime version.
---

# Add or update an asdf plugin

File: `mac/vars/asdf.config.yml`

Each entry in `asdf_plugins` has:

```yaml
- name: nodejs
  lts_version: 22.14.0
  plugin_url: https://github.com/asdf-vm/asdf-nodejs.git
```

1. Find the plugin's repository URL (from the asdf plugin list) and a valid version string for it. Version formats differ per plugin (Java uses `zulu-21.40.17`).
2. Append a new entry, or change `lts_version` to bump an existing one.
3. Run the `validate-changes` skill.

Notes:
- `tasks/asdf-plugin-install.yml` installs the version if missing, then rewrites that tool's line in `~/.tool-versions`.
- `tasks/extra-packages.yml` looks up the `nodejs` entry to find the Node version for npm packages. Do not rename or remove the `nodejs` entry without updating that file.
- Make sure `asdf` stays in `homebrew_installed_packages`.
