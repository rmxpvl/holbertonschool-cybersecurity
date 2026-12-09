#!/bin/bash
limit=$(date -d '30 minutes ago' +%s)
now=$(date +%s)

grep 'sshd' "$1" | while IFS= read -r line; do
    log_date=$(echo "$line" | awk '{print $1, $2, $3}')
    timestamp=$(date -d "$log_date" +%s)

    if [ "$timestamp" -ge "$limit" ] && [ "$timestamp" -le "$now" ]; then
        printf '%s\n' "$line"
    fi
done
