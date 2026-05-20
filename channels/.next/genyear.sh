#!/bin/sh

names='john	12
jane	82
james	30
brock	98
beck	40
billy	42
beth	61
aaron	28
allie	16
fred	72
katie	47
kelly	94
karl	39
sally	68
steve	86
frank	63'

gen_file() {
    seed=$(echo "$1" | md5 | sed -E 's,(.),\1\n,g')
    top=$(printf '%d' "0x$(echo "$seed" | head -n1)")
    idx=$(( top % 16 + 1 ))
    printf 'name\tid\tpoints\n' >"$1"
    for hex in $(yes "$seed" | head -n400); do
        name=$(echo "$names" | sed -n "${idx}p")
        conv=$(printf '%d' "0x$hex")
        dec=$(( conv + 1 ))
        printf '%s\t%s\n' "$name" "$dec" >>"$1"
        idx=$(( idx + 1 ))
        [ "$dec" -gt 12 ] && idx=$(( idx + 1 ))
        [ "$idx" -gt 16 ] && idx=1
        [ "$dec" -gt 4 ] && idx=$(( idx + 1 ))
        [ "$dec" -gt 8 ] && idx=$(( idx + 1 ))
        [ "$idx" -gt 16 ] && idx=1
    done
}

gen_file "$1"
