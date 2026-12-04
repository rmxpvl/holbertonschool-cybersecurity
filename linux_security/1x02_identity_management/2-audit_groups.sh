#!/bin/bash

while IFS=: read -r username _ uid _; do
    if [ "$uid" -ge 1000 ] && [ "$username" != "nobody" ]; then
        for group in disk docker shadow; do
            if id -nG "$username" | tr ' ' '\n' | grep -Fxq "$group"; then
                echo "$username:$group"
            fi
        done
    fi
done < "$1"