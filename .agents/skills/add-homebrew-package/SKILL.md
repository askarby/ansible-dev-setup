---
name: add-homebrew-package
description: Add a Homebrew formula, cask app, or tap to the macOS setup. Use when asked to install a CLI tool or GUI app.
---

# Add a Homebrew package

File: `mac/vars/homebrew.config.yml`

1. Decide the type:
   - CLI tool or library: `homebrew_installed_packages`
   - GUI app: `homebrew_cask_apps`
   - Third-party repository: `homebrew_taps` (currently `[]`), and use the full `tap/formula` name in the package list.
2. Check the name exists (`brew search <name>` / `brew info <name>`), if brew is available. Do not install anything.
3. Check the name is not already listed.
4. Add one `- name` line in the list, keeping it alphabetical and the existing indentation.
5. Run the `validate-changes` skill.

No task or `main.yml` changes are needed. The `geerlingguy.mac.homebrew` role reads these lists.
