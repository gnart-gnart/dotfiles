# History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS

# Completion
autoload -Uz compinit && compinit

# Homebrew (macOS and Linuxbrew)
for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x $b ]] && eval "$($b shellenv)" && break
done

export EDITOR=nvim

# Prompt
command -v starship >/dev/null && eval "$(starship init zsh)"

# Aliases
alias kiro=kiro-cli
alias unlock='echo "test" | gpg --clearsign > /dev/null'
