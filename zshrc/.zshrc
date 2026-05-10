# Source personal configuration (core shell setup)
source ~/.config/zsh/config.personal.zsh

# Source work configuration if running as work user
if [[ "$USER" == "halemba.jj" ]]; then
  source ~/.config/zsh/config.work.zsh
fi
