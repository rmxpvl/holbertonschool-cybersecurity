#!/bin/bash

until nc -z -w 1 "$1" 80; do
    echo "Waiting..."
    sleep 1
done

echo "Service UP!"