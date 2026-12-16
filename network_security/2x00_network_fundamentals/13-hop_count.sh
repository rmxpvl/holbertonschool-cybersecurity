#!/bin/bash
traceroute -n -w 1 "$1" | tail -n 1 | awk '{printf "%s", $1}'
