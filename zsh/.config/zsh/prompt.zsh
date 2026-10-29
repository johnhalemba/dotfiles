# ~/.config/zsh/prompt.zsh

# Prevent Python virtualenv from polluting the prompt
export VIRTUAL_ENV_DISABLE_PROMPT=1

FUNCNEST=100

(( $+commands[starship] )) && eval "$(starship init zsh)"

# direnv must hook in after anything that changes the prompt
if (( $+commands[direnv] )); then
  export DIRENV_LOG_FORMAT=$'\e[2mdirenv: %s\e[0m'  # dimmed
  eval "$(direnv hook zsh)"
fi
