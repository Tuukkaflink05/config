#!/bin/sh
# file update.sh
# automatically get differences in config files, add and commit them to git, perhaps even push

USERNAME=$(whoami)
REPO_DIR="/home/$USERNAME/Desktop/config"

GIT_GIT="$REPO_DIR/git/.gitconfig"
GIT_NVIM="$REPO_DIR/nvim/init.lua"
GIT_UBUNTU="$REPO_DIR/ubuntu_terminal/.bash_aliases"
GIT_VSCODE="$REPO_DIR/vscode/settings.json"
GIT_BASHRC="$REPO_DIR/ubuntu_terminal/.bashrc"
GIT_FASTFETCH="$REPO_DIR/fastfetch/config.jsonc"

GIT="/home/$USERNAME/.gitconfig"
NVIM="/home/$USERNAME/.config/nvim/init.lua"
UBUNTU="/home/$USERNAME/.bash_aliases"
VSCODE="/home/$USERNAME/.config/Code/User/settings.json"
BASHRC="/home/$USERNAME/.bashrc"
FASTFETCH="/home/$USERNAME/.config/fastfetch/config.jsonc"


COMMITED=false

cd "$REPO_DIR" || exit 1

printf 'config update running\n'

add_commit() {
    COMMITED=true
    git add -A
    printf '%s\n' "$1"
    git commit -m "update.sh auto commit" -m "$1"
}

difference() {
    if diff -q "$1" "$2" > /dev/null; then
        return 1
    else
        printf 'difference in files %s and %s\n' "$1" "$2"
        diff -u "$1" "$2" > fix.patch
        patch "$1" < fix.patch
        SUMMARY=$(grep -E '^(---|\+\+\+|@@ )' fix.patch)
        rm -f fix.patch
        add_commit "$SUMMARY"
    fi
}

difference "$GIT_GIT" "$GIT" || true
difference "$GIT_NVIM" "$NVIM" || true
difference "$GIT_UBUNTU" "$UBUNTU" || true
difference "$GIT_VSCODE" "$VSCODE" || true
difference "$GIT_BASHRC" "$BASHRC" || true
difference "$GIT_FASTFETCH" "$FASTFETCH" || true

printf '\n'

if [ "$COMMITED" = "true" ]; then
    printf '\n\ndifferences in config files trying to push\n'

    if GIT_TERMINAL_PROMPT=0 git push; then
        printf 'automatically Pushed to remote\n'
    else
        printf 'push failed check and push manually\n'
    fi
else
    printf 'update script ran but no differences so no pushes\n'
fi
