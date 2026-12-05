#!/bin/bash

if ! dpkg -s libpam-pwquality >/dev/null 2>&1; then
    apt-get update
    apt-get install -y libpam-pwquality
fi

sed -i '/pam_pwquality.so/s/$/ minlen=12 minclass=3/' "$2"