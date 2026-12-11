export ZSH="$HOME/.oh-my-zsh"
export PATH="$PATH:/opt/nvim-linux64/bin"
ZSH_THEME="agnoster_custom"
plugins=(git virtualenv zsh-autosuggestions)

source $ZSH/oh-my-zsh.sh
source $ZSH/custom/plugins/nerd-ls.zsh

export VIRTUAL_ENV_DISABLE_PROMPT=0

. "$HOME/.local/bin/env"

export EDITOR=nvim
export VISUAL=nvim

# opencode
export PATH=/home/francesco/.opencode/bin:$PATH
# claude (local)
export PATH=/home/francesco/.claude/local:$PATH

# kitty: carry the Python venv into new windows (see ~/.config/kitty/venv_launch.py)
if [[ -n $KITTY_WINDOW_ID ]]; then
  # activate the venv handed over by the window we were opened from
  [[ -f $KITTY_VENV/bin/activate ]] && source "$KITTY_VENV/bin/activate"
  unset KITTY_VENV

  # tell kitty which venv this shell is in, refreshed at every prompt
  _kitty_report_venv() {
    printf '\e]1337;SetUserVar=venv=%s\a' "$(print -rn -- "$VIRTUAL_ENV" | base64 -w0)"
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _kitty_report_venv
fi
