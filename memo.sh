#!/bin/bash

version="1"

config_file=~/.config/bin/memo.config

memo=""
memo_file=""

## Functions
memo_help() {
    cat <<EOF
memo v$version
Manage quick memos in console

# Help
    Show this help                      memo [--help | -h]

# Usage
    List all memos                      memo | memo [--list | -l]
    View a MEMO                         memo MEMO
    Create or edit a MEMO               memo [--edit | -e] MEMO
    Delete a MEMO                       memo [--delete | -d] MEMO

# Config
    Show config file                    memo [--config | -c]
    Configure memos folder              memo [--config | -c] memos_folder
    Configure memo extension            memo [--config | -c] memo_extension
    Configure viewer                    memo [--config | -c] viewer
    Configure editor                    memo [--config | -c] editor
EOF
}

memo_wrong_command() {
    cat << EOF
Wrong command. Help is shown :

EOF
    memo_help
    exit 1
}

memo_source_config_file_or_set_up() {
    if [ -e "$config_file" ]; then
        source $config_file
    else
        echo -e "Please follow those steps to install memo properly."

        install -d $(dirname $config_file)

        cat > $config_file <<OEF
memos_folder=~/memos
memo_extension=txt
viewer=cat
editor=nano
OEF

        memo -c memos_folder
        memo -c memo_extension
        memo -c viewer
        memo -c editor

        cat <<EOF

memo successfully installed.

EOF

        memo_help
        exit 0
    fi
}

memo_set_memo_and_memo_file() {
    memo=$1
    memo_file="$memos_folder/$memo.$memo_extension"
}

memo_list_memos() {
    for file in "$memos_folder/"*".$memo_extension";
    do
        if [[ "$file" == "$memos_folder/*.$memo_extension" ]]; then
            echo -e "There is no memo"
            break
        fi
        file=$(basename -s .$memo_extension "$file")
        echo -e $file
    done
}

memo_view_memo_else_list() {
    if [ -e "$memo_file" ]; then
        $viewer "$memo_file"
    else
        memo_list_memos
        echo -e "-> Memo $memo does not exist"
    fi
}

memo_edit_memo() {
    $editor "$memo_file"
}

memo_delete_memo() {
    rm -i "$memo_file"
}

memo_config_show() {
    cat <<EOF
# Location :
$config_file
# Content :
EOF
    $viewer "$config_file"
}

memo_config_edit_memos_folder() {
    read -p "Memos folder (currently $memos_folder) : " -e -i $memos_folder new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#memos_folder=.*#memos_folder=$new_value#g" $config_file
        mkdir -p $memos_folder
    fi
}

memo_config_edit_memo_extension() {
    read -p "Memo extension (currently $memo_extension) : " -e -i $memo_extension new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#memo_extension=.*#memo_extension=$new_value#g" $config_file
    fi
}

memo_config_edit_viewer() {
    read -p "Viewer (currently $viewer) : " -e -i $viewer new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#viewer=.*#viewer=$new_value#g" $config_file
    fi
}

memo_config_edit_editor() {
    read -p "Editor (currently $editor) : " -e -i $editor new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#editor=.*#editor=$new_value#g" $config_file
    fi
}

## Configure
memo_source_config_file_or_set_up

## Routing
if [[ "$1" = "-"* ]]; then
    case "$1" in
        "-c" | "--config")
            case "$2" in
                "memos_folder") memo_config_edit_memos_folder;;
                "memo_extension") memo_config_edit_memo_extension;;
                "viewer") memo_config_edit_viewer;;
                "editor") memo_config_edit_editor;;
                "") memo_config_show;;
                *) memo_wrong_command;;
            esac
            exit 0
            ;;
        "-d" | "--delete")
            if [[ -z $2 ]]; then
                memo_wrong_command
            fi
            memo_set_memo_and_memo_file $2
            memo_delete_memo
            ;;
        "-e" | "--edit")
            if [[ -z $2 ]]; then
                memo_wrong_command
            fi
            memo_set_memo_and_memo_file $2
            memo_edit_memo
            ;;
        "-h" | --help) memo_help;;
        "-l" | "--list") memo_list_memos;;
        *) memo_wrong_command;;
    esac
    exit 0
fi

if [[ -n $1 ]]; then
    memo_set_memo_and_memo_file $1
    memo_view_memo_else_list
    exit 0
fi

memo_list_memos
