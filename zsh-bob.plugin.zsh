#!/usr/bin/env zsh
# shellcheck disable=SC1090

# Exit if the 'bob' command can not be found
if ! (( $+commands[bob] )); then
    return
fi

# Add the 'bob' nvim-bin directory to the path
typeset -TUx PATH path
# Bob uses the platform data directory; older macOS releases used ~/.local/share.
() {
    local bob_bin
    if [[ "$OSTYPE" == darwin* ]]; then
        bob_bin="$HOME/Library/Application Support/bob/nvim-bin"
        if [[ ! -x "$bob_bin/nvim" && -x "$HOME/.local/share/bob/nvim-bin/nvim" ]]; then
            bob_bin="$HOME/.local/share/bob/nvim-bin"
        fi
    else
        bob_bin="${XDG_DATA_HOME:-$HOME/.local/share}/bob/nvim-bin"
    fi
    path=("$bob_bin" "${path[@]}")
}

# Completions directory for `bob` command
local COMPLETIONS_DIR="${0:A:h}/completions"

# Add completions to the FPATH
typeset -TUx FPATH fpath
fpath=("$COMPLETIONS_DIR" $fpath)

# If the completion file does not exist yet, then we need to autoload
# and bind it to `bob`. Otherwise, compinit will have already done that.
if [[ ! -f "$COMPLETIONS_DIR/_bob" ]]; then
    typeset -g -A _comps
    autoload -Uz _bob
    _comps[bob]=_bob
fi

# Generate and load completion in the background
bob complete zsh >| "$COMPLETIONS_DIR/_bob" &|
