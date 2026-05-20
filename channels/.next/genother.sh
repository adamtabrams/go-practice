#!/bin/sh

names='john	12
jane	82
james	30
fred	47
sally	94
frank	63'

gen_file() {
    hash=$(echo "$1" | md5)
    seed=$(echo "$hash" | sed -E 's,(.),\1\n,g')
    top=$(printf '%d' "0x$(echo "$seed" | head -n1)")
    idx=$(( top % 6 + 1 ))
    printf 'name\tid\tpoints\n' >"$1"
    for hex in $(yes "$seed" | head -n400); do
        name=$(echo "$names" | sed -n "${idx}p")
        conv=$(printf '%d' "0x$hex")
        dec=$(( conv + 1 ))
        min=$(( dec / 4 + 1 ))
        span="$min-$(( min * 2 + 8 ))"
        [ "$dec" -lt 6 ] && echo "$hash" | cut -c "$span" >>"$1"
        [ "$dec" -gt 13 ] && echo "$hash" | cut -c "$span" >>"$1"
        printf '%s\t%s\n' "$name" "$dec" >>"$1"
        idx=$(( idx + 1 ))
        [ "$dec" -gt 12 ] && idx=$(( idx + 1 ))
        [ "$idx" -gt 6 ] && idx=2
        [ "$dec" -gt 4 ] && idx=$(( idx + 1 ))
        [ "$dec" -gt 8 ] && idx=$(( idx + 1 ))
        [ "$idx" -gt 6 ] && idx=1
    done
}

gen_file "$1"
