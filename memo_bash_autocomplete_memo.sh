#!/bin/bash

memo_bash_autocomplete_memo() {
    local current_word=$2
    local previous_word=$3

    COMPREPLY=()

    if [ "$previous_word" == "memo" ]; then
        COMPREPLY+=($(compgen -W "--about --configure --delete --edit --help --list --path" -- "$current_word"))
        COMPREPLY+=($(compgen -W "$(memo --list--autocompletion)" -- "$current_word"))
    fi
    if [ "$previous_word" == "--delete" ] || [ "$previous_word" == "--edit" ] || [ "$previous_word" == "--path" ]; then
        COMPREPLY+=($(compgen -W "$(memo --list--autocompletion)" -- "$current_word"))
    fi
}

complete -o nosort -F memo_bash_autocomplete_memo memo
