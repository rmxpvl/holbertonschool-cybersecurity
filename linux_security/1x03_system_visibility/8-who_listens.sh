#!/bin/bash
ss -lntp "sport = :$1" | awk 'NR>1 {print $6}' | cut -d '"' -f 2
