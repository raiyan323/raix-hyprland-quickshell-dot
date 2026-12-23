#!/usr/bin/env bash

case "$1" in
    copy)
        printf '%s\n' "$2" | cliphist decode | wl-copy
        ;;

    delete)
        printf '%s\n' "$2" | cliphist delete
        ;;

    clear)
        cliphist wipe
        ;;
esac