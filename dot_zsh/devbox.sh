if command -v devbox &>/dev/null; then
  eval "$(devbox global shellenv --init-hook)"

  # -s rather than -f: an empty file left by a failed run must be regenerated.
  [[ -s "${HOME}/.oh-my-zsh/completions/_devbox" ]] || devbox completion zsh > ~/.oh-my-zsh/completions/_devbox
fi

alias db="devbox"
alias dba="devbox add"
alias dbl="devbox list"
alias dbs="devbox shell"
