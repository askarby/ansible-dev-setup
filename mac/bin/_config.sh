#!/bin/bash
if [ ${0##*/} == ${BASH_SOURCE[0]##*/} ]; then
    echo "WARNING"
    echo "This script is not meant to be executed directly!"
    echo "Use this script only by sourcing it."
    echo
    exit 1
fi

# Home directories
export DEV_SETUP_HOME="$HOME/.ansible-dev-setup"
export DOTFILES_HOME="$HOME/.dotfiles"
export CLI_TOOLS_HOME="$HOME/.cli-tools"

# Homebrew bin folder
export HOMEBREW_BIN="/opt/homebrew/bin"

# Github repositories
export REPO_ANSIBLE="https://github.com/askarby/ansible-dev-setup.git"
export REPO_DOTFILES="https://github.com/askarby/dotfiles"
export REPO_CLI_TOOLS="https://github.com/askarby/cli-tools.git"
