# MacOS Setup with Ansible

This repository contains an Ansible configuration for setting up a Mac from scratch. It's primary purpose is setting up a new Mac from scratch, but I endeavor to also use it for adding new software as I go so that it remains up to date. At the moment it's being used for setting up Apple Silicon based Macs running MacOS.

## Getting Started

Simply execute:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/askarby/ansible-dev-setup/main/mac/bin/bootstrap.sh)"
```

There's a simple shell script in `mac/bin/bootstrap.sh` which will perform the initial steps of:

1. Installing Xcode
2. Installing Ansible
3. Fetching required Ansible roles and collections

It also clones this repository to `~/.ansible-dev-setup`, the dotfiles repository to `~/.dotfiles` and the [cli-tools](https://github.com/askarby/cli-tools) repository (which contains `dotty`, a stow-style dotfiles manager) to `~/.cli-tools`. The paths and repository URLs are defined in `mac/bin/_config.sh`, which `bootstrap.sh` downloads from `main` and sources. The main playbook is `mac/main.yml`; its `cli-tools` tag installs cli-tools (links its executables into `~/.bin`) once Node.js is available through ASDF. The `dotfiles` tag then configures `dotty` for `~/.dotfiles` and links every package (`dotty link --all`); it never overwrites existing files, so a conflict makes that step fail until the file is moved away.

For future updates, `mac/bin/apply.sh` can be used to run just the Ansible playbook without the setup commands.

It's important to note that this isn't designed to be particularly robust, particularly when it comes to required env vars, it may be required to run this. Then close the terminal and open it again and re-run and then repeat this process a few times.

## What's installed

The easiest way to understand what's installed is to read the contents of `mac/main.yml` and the files in `mac/vars/`, this configuration is fairly specific to the range of development I do personally, but may serve as a useful starting point for others. The core components are:

- [ZSH](zsh) + [Oh My Zsh](ohmyzsh) as the primary shell
- Homebrew for package management
- ASDF for version management (along with plugins and default versions for python and javascript)
- Podman
- Lots of other tools and utilities

## Customising

Package lists and feature flags live in `mac/vars/*.config.yml`. Machine-specific overrides can go in `mac/config.yml` (gitignored).

<!-- Links -->
[zsh]: https://www.zsh.org/
[ohmyzsh]: https://ohmyz.sh/
