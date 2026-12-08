#!/bin/bash
ss -tln4H | awk '{print $4}' | cut -d ':' -f 2 | sort -nu