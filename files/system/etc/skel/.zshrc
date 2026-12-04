# Aquamarine Linux shell defaults. Ultramarine's starship prompt, fzf bindings
# and key bindings are appended by ultramarine-shell-config at image build time.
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
