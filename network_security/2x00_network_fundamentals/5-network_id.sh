#!/bin/bash
IFS='.' read -r a b c d <<< "$1"; IFS='.' read -r e f g h <<< "$2"; n1=$((a & e)); n2=$((b & f)); n3=$((c & g)); n4=$((d & h)); echo -n "$n1.$n2.$n3.$n4"