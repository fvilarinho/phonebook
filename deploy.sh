#!/usr/bin/env bash

# Checks the dependencies to run this script.
function checkDependencies() {
    if [ -z "$TERRAFORM_CMD" ]; then
        echo "terraform is not installed! Please install it first to continue!"

        exit 1
    fi
}

# Prepares the environment to run this script.
function prepareToExecute() {
    source ./functions.sh

    cd ./iac || exit 1
}

# Provision the resources.
function deploy() {
    $TERRAFORM_CMD init -migrate-state \
                        -upgrade \
                        -force-copy || exit 1

    $TERRAFORM_CMD plan -out=./phonebook.tfplan || exit 1
    $TERRAFORM_CMD apply ./phonebook.tfplan

    rm -f ./phonebook.tfplan
}

# Main function.
function main() {
    prepareToExecute
    checkDependencies
    deploy
}

main