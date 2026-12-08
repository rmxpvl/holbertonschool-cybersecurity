#!/bin/bash
ss -lnt4H | awk 'NR>1 {print $4}' | cut -d ':' -f 2 | sort -nu