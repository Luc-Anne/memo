#!/bin/bash

memo_bash_autocomplete_memo() {
    local current_word=$2
    if [[ ${current_word:0:1} == "-" ]]; then
        COMPREPLY=($(compgen -W "--about --configure --delete --edit --help --list --path" -- "$current_word"))
    else
        COMPREPLY=($(compgen -W "$(memo --list--autocompletion)" -- "$current_word"))
    fi
}

complete -F memo_bash_autocomplete_memo memo
