#!/usr/bin/env bash

sudo apt update && sudo apt upgrade -y
sudo apt install gh python3.14-venv -y

mkdir ~/dev

git clone https://github.com/bllacksheep/neovimrc ~/dev/neovimrc
cd ~/dev/neovimrc

python3 -m venv env
source env/bin/activate

pip install -U pip
pip install ansible-core
ansible-galaxy collection install community.general

ansible-playbook -c local -i 'localhost,' main.yaml -u $(whoami) --tags nvim,nightly,kickstart,bypassversioncheck,go -K
