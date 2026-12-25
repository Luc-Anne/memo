#!/bin/bash

## Constants

MEMO_VERSION="5"

MEMO_CONFIG_FOLDER=$HOME/.config/memo
MEMO_CONFIG_FILE=$MEMO_CONFIG_FOLDER/memo.config
MEMO_MEMOS_FOLDER_DEFAULT=$MEMO_CONFIG_FOLDER/memos

## Variables

memo=""
memo_file=""

## Utils

memo_convert_string_from_snakecase_to_capitalizecase() {
    echo $1 | sed 's/_/ /' | sed 's/./\U&/'
}

memo_is_line_exists_in_file() {
    local string=$1
    local file=$2

    return $(grep -q -x -F "$string" "$file")
}

## Functions

memo_wrong_command() {
    echo "Wrong command ('memo -h' to show help)"
    exit 1
}

memo_no_data_command_list_memos_empty() {
    echo "There is no memo ('memo -e MEMO' to create one or 'memo -h' to show help)"
    exit 0
}

memo_fail_command_memo_not_exist() {
    memo_usecase_list_memos
    echo "Failed command : Memo $memo does not exist. List of memos is shown above ('memo -h' to show help)"
    exit 1
}

memo_set_memo_and_memo_file() {
    memo=$1
    memo_file="$memos_folder/$memo.$memo_extension"
}

memo_list_memos_is_empty() {
    local file

    for file in "$memos_folder/"*".$memo_extension";
    do
        if [ -f "$file" ]; then
            return 1
        fi
    done
    return 0
}

memo_list_memos_echo() {
    local file

    for file in "$memos_folder/"*".$memo_extension";
    do
        if [ -f "$file" ]; then
            file=$(basename -s .$memo_extension "$file")
            echo $file
        fi
    done
}

memo_config_show() {
    local name
    local value

    echo "Current configuration of memo :"
    echo ""
    while IFS= read -r line; do
        name=$(memo_convert_string_from_snakecase_to_capitalizecase ${line%%=*})
        value=${line#*=}
        echo "$name : $value"
    done < $MEMO_CONFIG_FILE
}

memo_config_edit_memos_folder() {
    local new_value

    cat <<EOF
# Folder where your memos will be stored. Each memo is a file.
# By default : /home/freeroot/.config/memo/memos
EOF
    while true
        do
        read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!memos_folder@}) : " -e -i $memos_folder new_value
        if [ ! -d "$new_value" ]; then
            echo "# It is not a folder : please choose a folder for memos."
            continue;
        fi
        sed -i "s#memos_folder=.*#memos_folder=$new_value#g" $MEMO_CONFIG_FILE
        break;
    done
}

memo_config_edit_editor() {
    local new_value

    cat <<EOF
# App used to edit and save a memo.
# By default : nano
EOF
    read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!editor@}) : " -e -i $editor new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#editor=.*#editor=$new_value#g" $MEMO_CONFIG_FILE
    fi
}

memo_config_edit_viewer() {
    local new_value

    cat <<EOF
# App used to view a memo.
# By default : cat
EOF
    read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!viewer@}) : " -e -i $viewer new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#viewer=.*#viewer=$new_value#g" $MEMO_CONFIG_FILE
    fi
}

memo_config_edit_memo_extension() {
    local new_value

    cat <<EOF
# The file extension used to find your memo :
# - Must match with extension used by your editor and viewer.
# - Must match with your existing memos.
# - Can match with other apps of your choice than memo.
# By default : txt
EOF
    read -p "$(memo_convert_string_from_snakecase_to_capitalizecase ${!memo_extension@}) : " -e -i $memo_extension new_value
    if [ "$new_value" != "" ]; then
        sed -i "s#memo_extension=.*#memo_extension=$new_value#g" $MEMO_CONFIG_FILE
    fi
}

memo_config_edit_autocomplete_bash() {
    local choice
    local autocompletion_bash_source="source $MEMO_CONFIG_FOLDER/memo_bash_autocomplete_memo.sh"

    cat <<EOF
# Add Bash autocompletion ? Recommanded if you use Bash.
# It sets the [TAB] key for memo by adding "$autocompletion_bash_source" in $HOME/.bashrc
# By default : no
EOF
    read -p "Add Bash autocompletion ? [y/n] : " -e -i "no" choice
    if [[ $choice == [yY]* ]]; then
        if ! memo_is_line_exists_in_file "$autocompletion_bash_source" "$HOME/.bashrc"; then
            echo $autocompletion_bash_source >> $HOME/.bashrc
        fi
    fi
}

memo_config_edit() {
    echo "You can modify (or not) each value :"
    echo ""
    memo_config_edit_memos_folder
    echo ""
    memo_config_edit_editor
    echo ""
    memo_config_edit_viewer
    echo ""
    memo_config_edit_memo_extension
    echo ""
    echo "Additionnal configuration :"
    echo ""
    memo_config_edit_autocomplete_bash
    echo ""
    echo "Memo is successfully configured."
}

## Usecases : group Main use cases

memo_usecase_list_memos() {
    if [[ $(memo_list_memos_is_empty) ]]; then
        memo_no_data_command_list_memos_empty
    fi
    memo_list_memos_echo
}

memo_usecase_view_memo_else_list() {
    if [ -f "$memo_file" ]; then
        $viewer "$memo_file"
    else
        memo_fail_command_memo_not_exist
    fi
}

memo_usecase_edit_memo() {
    $editor "$memo_file"
}

memo_usecase_delete_memo() {
    if [ -f "$memo_file" ]; then
        rm -i "$memo_file"
    else
        memo_fail_command_memo_not_exist
    fi
}

## Usecases : group Secondary use cases

memo_usecase_echo_path() {
    if [ -f "$memo_file" ]; then
        echo "$memo_file"
    else
        memo_fail_command_memo_not_exist
    fi
}

## Usecases : group Other

memo_usecase_help() {
    cat <<EOF
Main use cases :
    List all memos                      memo | memo [--list | -l]
    View a MEMO                         memo MEMO
    Create or edit a MEMO               memo [--edit | -e] MEMO
    Delete a MEMO                       memo [--delete | -d] MEMO

Secondary use cases :
    Echo path of a MEMO                 memo [--path | -p] MEMO

Other :
    Show this help                      memo [--help | -h]
    Show informations about memo        memo --about
    Show configuration and configure    memo [--configure | -c]
EOF
}

memo_usecase_about() {
    cat <<EOF
Name : Memo
Version : $MEMO_VERSION
Description : Manage quick memos in console
Config file location : $MEMO_CONFIG_FILE
EOF
}

memo_usecase_config() {
    memo_config_show
    echo ""
    memo_config_edit
}

## Usecases : group Hidden

memo_usecase_list_memos_autocompletion() {
    memo_list_memos_echo
}

## Load configuration and autoconfiguration

memo_config_init() {
    mkdir -p $MEMO_CONFIG_FOLDER

    cat > $MEMO_CONFIG_FILE <<EOF
memos_folder=$MEMO_MEMOS_FOLDER_DEFAULT
editor=nano
viewer=cat
memo_extension=txt
EOF

    mkdir -p $MEMO_MEMOS_FOLDER_DEFAULT
}

memo_load_config() {
    if [ -f "$MEMO_CONFIG_FILE" ]; then
        source $MEMO_CONFIG_FILE
    else
        memo_config_init

        memo -c

        echo ""
        echo "Help is shown here :"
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
        "--list--autocompletion") memo_usecase_list_memos_autocompletion;;
        "-p" | "--path")
            if [[ -z $2 ]]; then
                memo_wrong_command
            fi
            memo_set_memo_and_memo_file $2
            memo_usecase_echo_path;;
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
