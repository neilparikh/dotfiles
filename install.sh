#!/usr/bin/env bash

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
curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
mkdir -p ~/.vim_backups ~/.vim/sessions
if [ -t 0 ] && [ -t 1 ]; then
    vim +PlugInstall
else
    vim -E -s -u ~/.vimrc +PlugInstall +qall
fi
