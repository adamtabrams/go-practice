#!/bin/sh

! which parallel >/dev/null && echo 'Must install "parallel" first' >&2 && exit
[ ! -d .next ] && echo 'Must execute from within the "channels" dir' >&2 && exit
[ ! -f .next/steps ] && touch .next/steps

prob_one() {
    echo 'You have three months of data regarding points for several team members.'
    echo 'Use the files in the "data" dir to calculate the mean points for each team member.'
    echo 'You must use golang channels.'
    echo 'The output of your program should be sorted by name and in the following format:'
    echo 'bob 6.43'
    echo 'john 5.08'
}

prob_two() {
    echo 'You have just received data for the other 9 months.'
    echo 'Use the additional files in the "data" dir to find mean points for each team member.'
    echo 'The output of your program should be sorted by name and in the following format:'
    echo 'bob 6.43'
    echo 'john 5.08'
}

prob_three() {
    echo 'The service that generates your data files is having issues.'
    echo 'Sometimes they contain extra lines of hex values.'
    echo 'These files will be over 6kB and should be completely ignored.'
    echo 'You should use os.Open and os.File.Stat to check the size of each file.'
    echo 'Use the files in the "flaky" dir to find mean points for each team member.'
    echo 'The output of your program should be sorted by name and in the following format:'
    echo 'bob 6.43'
    echo 'john 5.08'
}

prob_four() {
    echo 'The service that generates your data files has a new feature.'
    echo 'Or rather, a new bug. If the data was sumbitted past the deadline'
    echo 'the first part of the entry is added to the end of that month file'
    echo 'and the second part is added to the beginning of the next month file.'
    echo 'Your program needs to repair these entries and include them in the calculation.'
    echo 'Use the files in the "split" dir to find mean points for each team member.'
    echo 'You must use golang channels.'
    echo 'The output of your program should be sorted by name and in the following format:'
    echo 'bob 6.43'
    echo 'john 5.08'
}

prob_five() {
    echo 'Your program worked so well it is now going to be used for the whole company.'
    echo 'Lucky for you the data now represents an entire year and is stored in one file.'
    echo 'Use the "year/2026.txt" file to calculate the mean points for each team member.'
    echo 'You must use golang channels AND the os.File.ReadAt method.'
    echo 'Use float64 for your final averages to ensure correct answers are detected.'
    echo 'The output of your program should be sorted by name and in the following format:'
    echo 'bob 6.43179'
    echo 'john 5.08234'
}

months() { printf 'jan\nfeb\nmar\napr\nmay\njun\njul\naug\nsep\noct\nnov\ndec\n'; }
header() { printf 'name\tid\tpoints\n'; }

sum=$(echo 'one' | md5)
if ! grep -q "^$sum$" .next/steps; then
    [ ! -d data ] && mkdir data
    printf 'Generating challenge data...\n\n' >&2
    months | head -n3 | parallel './.next/gendata.sh data/{}.txt'
    echo "$sum" >>.next/steps
    prob_one >&2
    exit
fi

sum=$(echo 'two' | md5)
if ! grep -q "^$sum$" .next/steps; then
    if [ "$(base64 -D -i .next/check | sh -s data/*.txt)" = "$(go run .)" ]; then
        printf 'Your answer is correct\n\n' >&2
        echo "$sum" >>.next/steps
        [ ! -d save ] && mkdir save
        cp main.go save/main.go.1
    else
        printf 'Current answer is incorrect\n\n' >&2
        prob_one >&2
        exit
    fi
fi

sum=$(echo 'three' | md5)
if ! grep -q "^$sum$" .next/steps; then
    printf 'Generating additional challenge data...\n\n' >&2
    months | sed -n '4,12p' | parallel './.next/gendata.sh data/{}.txt'
    echo "$sum" >>.next/steps
    prob_two >&2
    exit
fi

sum=$(echo 'four' | md5)
if ! grep -q "^$sum$" .next/steps; then
    if [ "$(base64 -D -i .next/check | sh -s data/*.txt)" = "$(go run .)" ]; then
        printf 'Your answer is correct\n\n' >&2
        echo "$sum" >>.next/steps
        cp main.go save/main.go.2
    else
        printf 'Current answer is incorrect\n\n' >&2
        prob_two >&2
        exit
    fi
fi

sum=$(echo 'five' | md5)
if ! grep -q "^$sum$" .next/steps; then
    [ ! -d flaky ] && cp -r data flaky
    printf 'Generating additional challenge data...\n\n' >&2
    months | sort -R | head -n4 | parallel './.next/genother.sh flaky/{}.txt'
    echo "$sum" >>.next/steps
    prob_three >&2
    exit
fi

sum=$(echo 'six' | md5)
if ! grep -q "^$sum$" .next/steps; then
    temp=$(mktemp -d)
    mkdir "$temp/bak" && cp flaky/* "$temp/bak"
    find "$temp/bak"/* >"$temp/left"
    find flaky/* | sort -R >"$temp/right"
    paste -d '\n' "$temp/left" "$temp/right" | xargs -n2 mv
    rm -r "$temp"
    files=$(find flaky/* -size -6k)
    if [ "$(base64 -D -i .next/check | sh -s $files)" = "$(go run .)" ]; then
        printf 'Your answer is correct\n\n' >&2
        echo "$sum" >>.next/steps
        cp main.go save/main.go.3
    else
        printf 'Current answer is incorrect\n\n' >&2
        prob_three >&2
        exit
    fi
fi

sum=$(echo 'seven' | md5)
if ! grep -q "^$sum$" .next/steps; then
    printf 'Generating additional challenge data...\n\n' >&2
    [ -d split ] && rm -r split
    mkdir split
    lines=$(cat data/* | grep -v '^name')
    cd split && echo "$lines" | split -n12 && cd ..
    i=1
    for old in split/*; do
        mon=$(months | sed -n "${i}p")
        new="split/$mon.txt"
        header >"$new" && cat "$old" >>"$new" && rm "$old"
        i=$((i + 1))
    done
    echo "$sum" >>.next/steps
    prob_four >&2
    exit
fi

months_for() { months | sed -E "s|(.*)$|$1\n\1.txt|" | paste -d'/' - -; }

sum=$(echo 'eight' | md5)
if ! grep -q "^$sum$" .next/steps; then
    temp=$(mktemp -d) && header >"$temp/all.txt" && mkdir "$temp/split"
    for file in split/*; do
        sed -n '2,$p' "$file" >"$temp/$file"
    done
    files=$(months_for "$temp/split")
    cat $files >>"$temp/all.txt"
    v=$(base64 -D -i .next/check | sh -s "$temp/all.txt")
    rm -r "$temp"
    if [ "$v" = "$(go run .)" ]; then
        printf 'Your answer is correct\n\n' >&2
        echo "$sum" >>.next/steps
        cp main.go save/main.go.4
    else
        printf 'Current answer is incorrect\n\n' >&2
        prob_four >&2
        exit
    fi
fi

sum=$(echo 'nine' | md5)
if ! grep -q "^$sum$" .next/steps; then
    [ ! -d year ] && mkdir year
    printf 'Generating final challenge data...\n\n' >&2
    seq 1 26 | parallel './.next/genyear.sh year/{}.txt'
    temp=$(mktemp)
    mv year/1.txt "$temp"
    files=$(find year/*)
    for _ in $(seq 1 4); do
        old=$(echo "$files" | sort -R)
        cat $old | grep -v '^name' >>"$temp"
    done
    rm year/*.txt && mv "$temp" year/2026.txt
    echo "$sum" >>.next/steps
    prob_five >&2
    exit
fi

sum=$(echo 'ten' | md5)
if ! grep -q "^$sum$" .next/steps; then
    if [ "$(base64 -D -i .next/checklast | sh -s year/2026.txt)" = "$(go run .)" ]; then
        printf 'Your answer is correct\n\n' >&2
        echo "$sum" >>.next/steps
        cp main.go save/main.go.5
    else
        printf 'Current answer is incorrect\n\n' >&2
        prob_five >&2
        exit
    fi
fi

if grep -q "^$sum$" .next/steps; then
    echo 'You completed this entire challenge!' >&2
fi
