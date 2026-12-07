#!/bin/bash
ps -eo pid,comm,pcpu --sort=-%cpu --no-headers | head -n 1
