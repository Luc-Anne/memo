#!/bin/bash

## Constants
version="2"

config_folder=~/.config/memo
config_file=$config_folder/memo.config
memos_folder_default=$config_folder/memos

## Variables
memo=""
memo_file=""

## Utils
memo_convert_string_from_snakecase_to_capitalizecase() {
    echo $1 | sed 's/_/ /' | sed 's/./\U&/'
}

## Functions
memo_wrong_command() {
    echo -e "Wrong command ('memo -h' to show help)"
    exit 1
}

memo_set_memo_and_memo_file() {
    memo=$1
    memo_file="$memos_folder/$memo.$memo_extension"
}

memo_config_show() {
    echo -e "Current configuration : \n"
    while IFS= read -r line; do
        local name=$(memo_convert_string_from_snakecase_to_capitalizecase ${line%%=*})
        local value=${line#*=}
        echo -e "$name : $value"
    done < $config_file
}

memo_config_edit() {
    echo -e "\nYou can modify (or not) each value :"

    echo -e "\n# Folder where your memos will be stored. Each memo is a file."
    echo -e "# By default : /home/freeroot/.config/memo/memos"
    while true
        do
        read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!memos_folder@}) : " -e -i $memos_folder new_value
        if [ ! -d "$new_value" ]; then
            echo -e "It is not a folder : please choose a folder for memos."
            continue;
        fi
        sed -i "s#memos_folder=.*#memos_folder=$new_value#g" $config_file
        break;
    done

    echo -e "\n# App used to edit and save a memo."
    echo -e "# By default : nano"
    read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!editor@}) : " -e -i $editor new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#editor=.*#editor=$new_value#g" $config_file
    fi

    echo -e "\n# App used to view a memo."
    echo -e "# By default : cat"
    read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!viewer@}) : " -e -i $viewer new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#viewer=.*#viewer=$new_value#g" $config_file
    fi

    echo -e "\n# The file extension used to find your memo :"
    echo -e "# - Must match with extension used by your editor and viewer."
    echo -e "# - Must match with your existing memos."
    echo -e "# - Can match with other apps of your choice than memo."
    echo -e "# By default : txt"
    read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!memo_extension@}) : " -e -i $memo_extension new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#memo_extension=.*#memo_extension=$new_value#g" $config_file
    fi

    echo -e "\nMemo is successfully configured."
}

## Usecases : group usecases
memo_usecase_list_memos() {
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

memo_usecase_view_memo_else_list() {
    if [ -f "$memo_file" ]; then
        $viewer "$memo_file"
    else
        memo_usecase_list_memos
        echo -e "-> Memo $memo does not exist. List is shown above."
    fi
}

memo_usecase_edit_memo() {
    $editor "$memo_file"
}

memo_usecase_delete_memo() {
    rm -i "$memo_file"
}

## Usecases : group other
memo_usecase_help() {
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

memo_usecase_about() {
    cat <<EOF
Name : Memo
Version : $version
Description : Manage quick memos in console
Config file location : $config_file
EOF
}

memo_usecase_config() {
    memo_config_show
    memo_config_edit
}

## Load configuration and autoconfiguration
memo_config_init() {
    mkdir -p $config_folder

    cat > $config_file <<OEF
memos_folder=$memos_folder_default
memo_extension=txt
viewer=cat
editor=nano
OEF

    mkdir -p $memos_folder_default
}

memo_load_config() {
    if [ -f "$config_file" ]; then
        source $config_file
    else
        memo_config_init

        memo -c

        echo -e "\nHelp is shown here :"
        memo_usecase_help

        exit 0
    fi
}

memo_load_config

## Routing, parse data and call usecase
if [[ "$1" = "-"* ]]; then
    case "$1" in
        "--about") memo_usecase_about;;
        "-c" | "--configure")
            case "$2" in
                "") memo_usecase_config;;
                *) memo_wrong_command;;
            esac
            exit 0
            ;;
        "-d" | "--delete")
            if [[ -z $2 ]]; then
                memo_wrong_command
            fi
            memo_set_memo_and_memo_file $2
            memo_usecase_delete_memo
            ;;
        "-e" | "--edit")
            if [[ -z $2 ]]; then
                memo_wrong_command
            fi
            memo_set_memo_and_memo_file $2
            memo_usecase_edit_memo
            ;;
        "-h" | --help) memo_usecase_help;;
        "-l" | "--list") memo_usecase_list_memos;;
        *) memo_wrong_command;;
    esac
    exit 0
fi

if [[ -n $1 ]]; then
    memo_set_memo_and_memo_file $1
    memo_usecase_view_memo_else_list
    exit 0
fi

memo_usecase_list_memos
