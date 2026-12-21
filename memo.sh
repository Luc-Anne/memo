#!/bin/bash

version="1"

config_file=~/.config/bin/memo.config

memo=""
memo_file=""

## Functions
memo_help() {
    cat <<EOF
Use cases :
    List all memos                      memo | memo [--list | -l]
    View a MEMO                         memo MEMO
    Create or edit a MEMO               memo [--edit | -e] MEMO
    Delete a MEMO                       memo [--delete | -d] MEMO

Other :
    Show this help                      memo [--help | -h]
    Show informations about memo        memo --about
    Show configuration and configure    memo [--configure | -c]
EOF
}

memo_about() {
    cat <<EOF
Name : Memo
Version : $version
Description : Manage quick memos in console
Config file location : $config_file
EOF
}

memo_wrong_command() {
    echo -e "Wrong command ('memo -h' to show help)"
    exit 1
}

memo_source_config_file_or_set_up() {
    if [ -e "$config_file" ]; then
        source $config_file
    else
        install -d $(dirname $config_file)

        cat > $config_file <<OEF
memos_folder=~/memos
memo_extension=txt
viewer=cat
editor=nano
OEF

        memo -c

        echo -e "\nHelp is shown here :"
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
            echo -e "There is no memo ('memo -e MEMO' to create one)"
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
    echo -e "Current configuration : \n"
    cat "$config_file"
}

memo_config_edit() {
    echo -e "\nPlease follow those steps to configure memo properly :\n"

    read -p "Memos folder : " -e -i $memos_folder new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#memos_folder=.*#memos_folder=$new_value#g" $config_file
        mkdir -p $memos_folder
    fi

    read -p "Memo extension : " -e -i $memo_extension new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#memo_extension=.*#memo_extension=$new_value#g" $config_file
    fi

    read -p "Viewer : " -e -i $viewer new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#viewer=.*#viewer=$new_value#g" $config_file
    fi

    read -p "Editor : " -e -i $editor new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#editor=.*#editor=$new_value#g" $config_file
    fi
    echo -e "\nMemo is successfully configured."
}

## Configure
memo_source_config_file_or_set_up

## Routing
if [[ "$1" = "-"* ]]; then
    case "$1" in
        "--about")
            memo_about
            ;;
        "-c" | "--configure")
            case "$2" in
                "")
                    memo_config_show
                    memo_config_edit;;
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
