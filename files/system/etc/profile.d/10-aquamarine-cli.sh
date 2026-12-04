# Aquamarine Linux command line defaults.
# zsh gets the same aliases from /etc/skel/.zshrc and Ultramarine's shell config.

export EDITOR="${EDITOR:-micro}"
export VISUAL="${VISUAL:-micro}"

if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -l --icons=auto --group-directories-first'
    alias la='eza -la --icons=auto --group-directories-first'
fi

if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
fi
