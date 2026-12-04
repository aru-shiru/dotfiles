# Start Fresh on New Machine

1. Install zsh
```
# Mac
brew install zsh

# Debian
apt install zsh
```

2. Install Oh My Zsh
```
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

3. Install zsh plugins
```
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

git clone https://github.com/marlonrichert/zsh-autocomplete.git ~/.zsh/zsh-autocomplete

# update .zshrc
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

# and add this right above `source $ZSH/oh-my-zsh.sh`, not near the end.
# Oh My Zsh runs compinit; if zsh-autocomplete loads after it, it deletes and
# rebuilds the completion dump on every shell start (~2-3s before you can type).
source $HOME/.zsh/zsh-autocomplete/zsh-autocomplete.plugin.zsh
```

4. Config zsh
```
# create .zshenv file and paste this
export ZDOTDIR="$HOME/.config/zsh"
export EDITOR=hx

# move the zsh config to .config folder
mkdir -p $HOME/.config/zsh
mv $HOME/.zshrc $HOME/.config/zsh/.zshrc
```

5. Set the prompt theme
```
# in $ZDOTDIR/.zshrc, above `source $ZSH/oh-my-zsh.sh`
ZSH_THEME="agnoster"

# hide user@hostname in the prompt
DEFAULT_USER=$USER

# agnoster colors from the gruvbox dark palette, to match tmux and helix
AGNOSTER_DIR_FG='#282828'
AGNOSTER_DIR_BG='#83a598'          # blue
AGNOSTER_CONTEXT_FG='#ebdbb2'
AGNOSTER_CONTEXT_BG='#3c3836'      # bg1, same as the tmux status bar
AGNOSTER_GIT_CLEAN_FG='#282828'
AGNOSTER_GIT_CLEAN_BG='#b8bb26'    # green
AGNOSTER_GIT_DIRTY_FG='#282828'
AGNOSTER_GIT_DIRTY_BG='#fabd2f'    # yellow, same as the active tmux tab
AGNOSTER_VENV_FG='#282828'
AGNOSTER_VENV_BG='#8ec07c'         # aqua
AGNOSTER_STATUS_FG='#ebdbb2'
AGNOSTER_STATUS_BG='#3c3836'
AGNOSTER_STATUS_RETVAL_FG='#fb4934' # red
AGNOSTER_STATUS_ROOT_FG='#fabd2f'
AGNOSTER_STATUS_JOB_FG='#8ec07c'
```

6. Install helix editor
```
# Mac
brew install helix

# Debian
sudo add-apt-repository ppa:maveonair/helix-editor
sudo apt update
sudo apt install helix
```

7. Install zed editor and its cli
```
# Mac
# the cask also links the `zed` command into /opt/homebrew/bin
brew install --cask zed

# Debian
# installs the app and puts the `zed` command in ~/.local/bin
curl -f https://zed.dev/install.sh | sh
echo 'export PATH="$HOME/.local/bin:$PATH"' >> $ZDOTDIR/.zshrc
```

8. Install tmux
```
# Mac
brew install tmux

# Debian
apt install tmux
```

9. Configure git
```
# Mac
brew install git-lfs

# Debian
sudo apt install git-lfs

git config --global user.name "Muhammad Dzul Arsyil"
git config --global user.email "dzularsyil.muhammad@gmail.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git lfs install
```

10. Clone dotfiles
```
git clone https://github.com/aru-shiru/dotfiles.git
```

11. Install kitty terminal

Both use the official installer from kitty's author. Run the commands from the folder you
cloned dotfiles into, because they link the config from there.

Ubuntu / Linux (installs to ~/.local/kitty.app)
```
sudo apt install curl xz-utils unzip fontconfig
curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n

# put kitty and kitten on PATH (~/.local/bin is on PATH from the zed step)
mkdir -p ~/.local/bin ~/.local/share/applications
ln -sf ~/.local/kitty.app/bin/kitty ~/.local/kitty.app/bin/kitten ~/.local/bin/

# add kitty to the app launcher, opening maximized like on the Mac
cp ~/.local/kitty.app/share/applications/kitty.desktop ~/.local/kitty.app/share/applications/kitty-open.desktop ~/.local/share/applications/
sed -i "s|Icon=kitty|Icon=$HOME/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g" ~/.local/share/applications/kitty*.desktop
sed -i "s|Exec=kitty|Exec=$HOME/.local/kitty.app/bin/kitty|g" ~/.local/share/applications/kitty*.desktop
sed -i "s|^Exec=\(.*/kitty\)$|Exec=\1 --start-as=maximized|" ~/.local/share/applications/kitty.desktop

# the font
mkdir -p ~/.local/share/fonts/MonaspiceNerdFont
curl -fL -o /tmp/Monaspace.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Monaspace.zip
unzip -o /tmp/Monaspace.zip -d ~/.local/share/fonts/MonaspiceNerdFont
fc-cache -f

# the config
mkdir -p ~/.config/kitty
ln -sf "$PWD/dotfiles/kitty/kitty.conf" ~/.config/kitty/kitty.conf
```

Mac (installs to /Applications/kitty.app)
```
curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n

# put kitty and kitten on PATH
ln -sf /Applications/kitty.app/Contents/MacOS/kitty /Applications/kitty.app/Contents/MacOS/kitten ~/.local/bin/

# the font
brew install --cask font-monaspice-nerd-font

# the config, and open maximized when launched from the Dock, Finder or Spotlight
mkdir -p ~/.config/kitty
ln -sf "$PWD/dotfiles/kitty/kitty.conf" ~/.config/kitty/kitty.conf
ln -sf "$PWD/dotfiles/kitty/macos-launch-services-cmdline" ~/.config/kitty/macos-launch-services-cmdline
```

To update kitty later, run the installer again.

12. Install mise
```
# Mac
brew install mise
echo 'eval "$(mise activate zsh)"' >> $ZDOTDIR/.zshrc

# Debian
# build tools for compiling runtimes, see the notes at the top of mise.config.toml
sudo apt install build-essential
curl https://mise.run | sh
echo 'eval "$(~/.local/bin/mise activate zsh)"' >> $ZDOTDIR/.zshrc
```

In `.zshrc`, put any line that adds a tool to PATH above `mise activate` if a project can
also pin that tool in its `mise.toml`, such as the Google Cloud SDK. A line below it puts
the tool in front of mise, so the project's pinned version is skipped. Don't add mise's install folders
(like `~/.local/share/mise/installs/python/3.14.3/bin`) to PATH by hand: mise already adds
the active versions.
```
# Google Cloud SDK (Mac, from `brew install --cask gcloud-cli`), above mise activate
source /opt/homebrew/share/google-cloud-sdk/path.zsh.inc
source /opt/homebrew/share/google-cloud-sdk/completion.zsh.inc

eval "$(mise activate zsh)"

# gcloud runs on mise's python, so this goes below mise activate
export CLOUDSDK_PYTHON="$(which python)"
```

Then restart the shell and install every tool from the dotfiles config
```
mkdir -p ~/.config/mise
cp ./dotfiles/mise.config.toml ~/.config/mise/config.toml
mise install
```

13. Set up Claude Code
```
# run this from the folder you cloned dotfiles into
# it links to files in the clone, so keep the clone where it is
./dotfiles/.claude/setup.sh
```
Then follow "On a new machine" in `.claude/port-guide.md`.
