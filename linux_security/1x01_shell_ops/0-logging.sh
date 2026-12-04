#!/bin/bash
exec > "$1" 2>&1; printf "Starting Task\nDoing Work\nError: Work Failed\n" >&1