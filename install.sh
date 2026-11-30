#!/usr/bin/env bash

# Coder clones this repo to ~/.config/coderv2/dotfiles; point ~/dotfiles at
# wherever it actually lives so the paths below (and in bashrc/vimrc) work
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ "$DIR" != "$HOME/dotfiles" ] && ln -sfn "$DIR" "$HOME/dotfiles"

# Symlink $1 to $2, moving any existing file at $2 to $2.bak first
link() {
    local src="$1" dest="$2"
    # Already linked correctly: nothing to do (keeps re-runs from clobbering the .bak)
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        return
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        echo "Backing up $dest to $dest.bak"
        mv "$dest" "$dest.bak"
    fi
    ln -s "$src" "$dest"
}

link ~/dotfiles/vimrc ~/.vimrc
link ~/dotfiles/bashrc ~/.bashrc
link ~/dotfiles/bash_profile ~/.bash_profile
link ~/dotfiles/inputrc ~/.inputrc
link ~/dotfiles/gitconfig ~/.gitconfig
link ~/dotfiles/tmux.conf ~/.tmux.conf

# Make bash the login shell, if it isn't already
BASH_PATH="$(command -v bash)"
if command -v getent >/dev/null; then
    CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7)"
else
    CURRENT_SHELL="$SHELL"
fi
if [ "$(basename "$CURRENT_SHELL")" != "bash" ]; then
    # -n: fail instead of prompting for a password (Coder runs this without a terminal)
    sudo -n chsh -s "$BASH_PATH" "$USER" \
        || echo "Couldn't change login shell; run: chsh -s $BASH_PATH"
fi

curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
mkdir -p ~/.vim_backups ~/.vim/sessions
if [ -t 0 ] && [ -t 1 ]; then
    vim +PlugInstall
else
    vim -E -s -u ~/.vimrc +PlugInstall +qall
fi
