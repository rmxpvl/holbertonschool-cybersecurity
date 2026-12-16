#!/bin/bash
if ip route get "$1" | grep -q "via"; then echo -n "REMOTE"; else echo -n "LOCAL"; fi