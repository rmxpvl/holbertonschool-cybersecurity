#!/bin/bash
ip -4 addr show tun0 | awk '/inet / {split($2, a, "/"); printf "%s", a[1]}'