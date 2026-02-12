#!/bin/bash

expected_output="$1"
student_output="$2"

original_dir=$(pwd)

while read -r wustl_key || [[ -n "$wustl_key" ]]; do
    wustl_key=$(echo "$wustl_key" | tr -d '\r')
    [[ -z "$wustl_key" ]] && continue

    score=0

    if ! git clone "https://github.com/CSE2307SP26/${wustl_key}.git" 2>/dev/null; then
        echo "$wustl_key $score"
        continue
    fi

    cd "$wustl_key" || { echo "$wustl_key $score"; cd "$original_dir"; continue; }

    if ! git checkout -q cipher 2>/dev/null; then
        echo "$wustl_key $score"
        cd "$original_dir" && rm -rf "$wustl_key"
        continue
    fi

    on_time=$(git rev-list -n 1 --before='2026-02-12 10:00:00 -0600' cipher 2>/dev/null)
    if [[ -z "$on_time" ]]; then
        echo "$wustl_key $score"
        cd "$original_dir" && rm -rf "$wustl_key"
        continue
    fi
    git checkout -q "$on_time" 2>/dev/null

    if ! javac Cipher.java 2>/dev/null; then
        echo "$wustl_key $score"
        cd "$original_dir" && rm -rf "$wustl_key"
        continue
    fi

    if ! java Cipher </dev/null >/dev/null 2>&1; then
        echo "$wustl_key $score"
        cd "$original_dir" && rm -rf "$wustl_key"
        continue
    fi

    if [[ -f "$student_output" ]]; then
        if diff -q "$student_output" "$original_dir/$expected_output" >/dev/null 2>&1; then
            score=1
        fi
    fi

    echo "$wustl_key $score"

    cd "$original_dir" && rm -rf "$wustl_key"
done
