#!/bin/bash
#
#  ____   ___   ___  ______  ___________ ____   ____ ____  
# |    \ /   \ /   \|      |/ ___|      |    \ /    |    \ 
# |  o  |     |     |      (   \_|      |  D  |  o  |  o  )
# |     |  O  |  O  |_|  |_|\__  |_|  |_|    /|     |   _/ 
# |  O  |     |     | |  |  /  \ | |  | |    \|  _  |  |   
# |     |     |     | |  |  \    | |  | |  .  |  |  |  |   
# |_____|\___/ \___/  |__|   \___| |__| |__|\_|__|__|__|   
#  Ansible Configuration
#
# ... This installs pre-requirements, clones required repositories
#     to allow for performing the Ansible installation!

# Abort on the first failing command
set -e

#################################################
# Configuration (setup variables used in script #
#################################################
# ... All variables are defined in _config.sh (and only there). As this script
#     is run through "sh -c" and "curl", the repository isn't available yet,
#     so _config.sh is downloaded to a temporary file and sourced from there.
CONFIG_URL=https://raw.githubusercontent.com/askarby/ansible-dev-setup/main/mac/bin/_config.sh
CONFIG_FILE=$(mktemp)
trap 'rm -f "$CONFIG_FILE"' EXIT

if ! curl -fsSL "$CONFIG_URL" -o "$CONFIG_FILE"; then
  echo "[ERROR] Unable to download configuration from: $CONFIG_URL"
  exit 1
fi
. "$CONFIG_FILE"

#############
# Functions #
#############
# clone_or_update <description> <repository url> <target directory>
clone_or_update () {
  local DESCRIPTION="$1"
  local URL="$2"
  local TARGET="$3"

  if [ -d "$TARGET/.git" ]; then
    echo "[INFO] Github repository ($DESCRIPTION) has been cloned, updating it instead!"
    echo ""
    git -C "$TARGET" pull origin main
    echo ""
  else
    echo "[INFO] Github repository ($DESCRIPTION) has NOT been cloned, cloning into: $TARGET..."
    echo ""
    git clone "$URL" "$TARGET"
    echo ""
  fi
}

######################
# Xcode installation #
######################
if ! xcode-select -p > /dev/null 2> /dev/null; then
    echo "[INFO] Xcode (command line developer tools) doesn't seem to have been installed - launching installer"
    echo ""
    echo "... please look for Xcode installation window (should be visible on screen, or at least in Dock)"
    echo "    when installation is done, run this command again!"
    echo ""

    xcode-select --install
    exit 1
else 
    echo "[INFO] Xcode seems to be installed, moving on to next step!"
    echo ""
fi

####################################
# Clone ansible (setup) repository #
####################################
clone_or_update "with ansible setup" "$REPO_ANSIBLE" "$DEV_SETUP_HOME"

#############################
# Clone dotfiles repository #
#############################
clone_or_update "with dot files" "$REPO_DOTFILES" "$DOTFILES_HOME"

##############################
# Clone cli-tools repository #
##############################
clone_or_update "with cli-tools" "$REPO_CLI_TOOLS" "$CLI_TOOLS_HOME"

####################
# Install Homebrew #
####################
if [ -d "$HOMEBREW_BIN" ]; then
  echo "[INFO] Homebrew seems to be installed, moving on to next step!"
  echo ""
else
  echo "[INFO] Homebrew does not seem to be installed - installing it!"
  echo ""
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo ""
fi

###################
# Install Ansible #
###################
# ... Homebrew was installed in the step above, make sure its binaries are on the path
export PATH="$HOMEBREW_BIN:$PATH"

for FORMULA in ansible ansible-lint; do
  if brew list --formula "$FORMULA" > /dev/null 2> /dev/null; then
    echo "[INFO] $FORMULA seems to be installed, moving on to next step!"
    echo ""
  else
    echo "[INFO] $FORMULA doesn't seem to have been installed - installing it with Homebrew!"
    echo ""
    brew install "$FORMULA"
    echo ""
  fi
done

######################################
# Install (add) Ansible requirements #
######################################
echo "[INFO] Adding requirements to Ansible Galaxy!"
ansible-galaxy install -r "$DEV_SETUP_HOME/mac/requirements.yml"
echo ""

echo "[INFO] Bootstrap completed!"
echo ""
echo "... you're now ready to install ansible packages, go ahead and invoke: $DEV_SETUP_HOME/mac/bin/apply.sh!"