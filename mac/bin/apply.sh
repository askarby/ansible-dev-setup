#!/bin/bash
#
#   ____ ____  ____  _     __ __ 
#  /    |    \|    \| |   |  |  |
# |  o  |  o  |  o  | |   |  |  |
# |     |   _/|   _/| |___|  ~  |
# |  _  |  |  |  |  |     |___, |
# |  |  |  |  |  |  |     |     |
# |__|__|__|  |__|  |_____|____/    
# Ansible Configuration
#
# ... This installs performs the actual Ansible execution!

# Abort on the first failing command
set -e

# Get absolute path to "bin"-folder
SCRIPT_DIR=$(dirname -- "$(readlink -f -- "$BASH_SOURCE")")

# Various (script) inclusions
. $SCRIPT_DIR/_util.sh

#################################################
# Configuration (setup variables used in script #
#################################################
# Include configuration script
. $SCRIPT_DIR/_config.sh

#########################################
# Update path (required to run dockutil #
#########################################
export PATH=$HOMEBREW_BIN:$PATH

############################################
# Check Repositories have been checked out #
############################################
assert_directory_exists "$DEV_SETUP_HOME" "[ERROR] Ansible repository has not been checked out, consider running bootstrap.sh first!"
assert_directory_exists "$DOTFILES_HOME" "[ERROR] .dotfiles repository has not been checked out, consider running bootstrap.sh first!"
assert_directory_exists "$CLI_TOOLS_HOME" "[ERROR] cli-tools repository has not been checked out, consider running bootstrap.sh first!"

#####################################################################
# Password handling                                                 #
# Some tools (e.g. Homebrew casks) call sudo themselves without a   #
# terminal. sudo then needs an "askpass helper" to get the password.#
# We ask once, keep it in a private temp file and remove it on exit.#
#####################################################################
umask 077
SECRET_DIR=$(mktemp -d)
trap 'rm -rf "$SECRET_DIR"' EXIT

read -rsp "Password (for sudo): " SUDO_PASSWORD
echo
sudo -k
if ! printf '%s\n' "$SUDO_PASSWORD" | sudo -S -v 2>/dev/null; then
    echo "[ERROR] Incorrect password."
    exit 1
fi

printf '%s\n' "$SUDO_PASSWORD" > "$SECRET_DIR/password"
unset SUDO_PASSWORD
printf '#!/bin/sh\ncat "%s"\n' "$SECRET_DIR/password" > "$SECRET_DIR/askpass.sh"
chmod 700 "$SECRET_DIR/askpass.sh"
export SUDO_ASKPASS="$SECRET_DIR/askpass.sh"

# The Homebrew role hands "ansible_become_password" to the homebrew_cask module,
# which uses it for its own sudo calls. Expose the password as that variable
# (JSON-encoded, so special characters are safe) through a private vars file.
python3 -c 'import json,sys; print(json.dumps({"ansible_become_password": open(sys.argv[1]).read().rstrip("\n")}))' \
    "$SECRET_DIR/password" > "$SECRET_DIR/vars.json"

################
# Run playbook #
################
ansible-playbook -i "localhost," -c local "$SCRIPT_DIR/../main.yml" --extra-vars "@$SECRET_DIR/vars.json"