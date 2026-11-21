---
name: add-npm-package
description: Add a global npm package installed through the asdf-managed Node.js. Use when asked to install a Node-based CLI globally.
---

# Add a global npm package

File: `mac/vars/packages.config.yml`

```yaml
npm_packages:
  - name: kill-port
    state: present
    version: "^2.0.1"
```

1. Confirm the package name on npm.
2. Append an entry with `name`, `state: present`, and `version` (a semver range or `"latest"`). `state` and `version` are optional, but keep entries explicit like the existing ones.
3. Run the `validate-changes` skill.

Notes:
- `tasks/extra-packages.yml` installs these with the `npm` module, with the PATH pointing at the asdf Node install, then runs `asdf reshim nodejs`.
- Apply only this part with `--tags extra-packages` (a human runs it).
