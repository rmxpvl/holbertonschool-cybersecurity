#!/bin/bash

awk -F: '$3 >= 1000 && $1 != "nobody" {print $1}' "$1" | while read -r username; do
    for group in disk docker shadow; do
        if id -nG "$username" | tr ' ' '\n' | grep -Fxq "$group"; then
            echo "$username:$group"
        fi
    done
done