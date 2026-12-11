#!/usr/bin/env bash
DOT_DIRECTORY=~/.dotfiles
cd ${DOT_DIRECTORY}

failed=0
for f in .??*
do
  [ ${f} = ".git" ] && continue
  [ ${f} = ".gitignore" ] && continue
  [ ${f} = ".gitattributes" ] && continue
  ln -snfv ${DOT_DIRECTORY}/${f} ${HOME}/${f}
  if [ $? -ne 0 ]; then
    failed=1
  fi
done
if [ $failed -eq 0 ]; then
  echo $(tput setaf 2)Deploy dotfiles complete! ✔︎$(tput sgr0)
fi

failed=0
mkdir -p ~/.local/bin
for f in ${DOT_DIRECTORY}/bin/*
do
  ln -snfv ${f} ~/.local/bin/$(basename ${f})
  if [ $? -ne 0 ]; then
    failed=1
  fi
done
if [ $failed -eq 0 ]; then
  echo $(tput setaf 2)Deploy bin scripts complete! ✔︎$(tput sgr0)
fi

# Neovim: ~/.config/nvim -> ~/.dotfiles/nvim
# プラグインは初回起動時に lazy.nvim が、LSP サーバー等は mason が自動でインストールする。
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
mkdir -p "$config_home"
if [ -e "$config_home/nvim" ] && [ ! -L "$config_home/nvim" ]; then
  mv -v "$config_home/nvim" "$config_home/nvim.bak-$(date +%Y%m%d%H%M%S)"
fi
if ln -snfv ${DOT_DIRECTORY}/nvim "$config_home/nvim"; then
  echo $(tput setaf 3)neovim config file linkage complete! ✔︎$(tput sgr0)
fi
