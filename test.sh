#!/bin/bash

# Runs local tests for all bats files: test/*.bats
# Using installation from /media/markus/BigBerta/code/stock-analyse/script/install-bats.sh

# https://github.com/bats-core/bats-core
# https://github.com/ztombol/bats-assert

# Windows bash:
# cd /D/code
# git clone https://github.com/bats-core/bats-core.git
# git clone https://github.com/bats-core/bats-assert.git
# cd bats-core
# ./install.sh ~
# 4 dirs are created in ~ (/c/Users/info/bin/bats)
# /libexec, /bin, /share and /lib
# bats --version

# Mint bash:
# . /media/markus/BigBerta/code/stock-analyse/script/install-bats.sh
# Installation under /home/markus/test/test_helper/batscore/bin
# ./bats -v

# To get rid of carrage returns, may run:
# sed -i 's/\r//g' script/constants.sh
# sed -i 's/\r//g' simulate/simulate-buyLowMACDNegativ-sellHighStoch.sh

# Call: . test.sh (NOT ./test.sh -> old version!)
# For time messurement use 'gnomon'
# npm install -g gnomon
# Call: . test.sh | gnomon --medium=1.0 --high=4.0 --ignore-blank --real-time=100

html-validate-file() {
    _filenameParam=$1
    if html-validate --config .htmlvalidate.json "$_filenameParam"
    then
        echo html-validate "$_filenameParam"
    else
        echo ERROR: echo html-validate ... 1>&2
        read -n1 -r -p "Hit ANY KEY!"
        #exit 1
    fi    
}

shellcheck-files() {
    _filenameParam=$1
    echo shellcheck "$_filenameParam"
    for filename in $_filenameParam; do
        # shellcheck disable=SC2002
        cat "$filename" | tr -d '\r' > "$filename""1"
        rm "$filename"
        mv "$filename""1" "$filename"
    done
    for filename in $_filenameParam; do
        shellcheck --shell=bash "$filename"
    done
}

START_TIME_MEASUREMENT=$(date +%s);

echo html-validate ...
html-validate-file "out/_result.html"
html-validate-file "out/BEI.html"
html-validate-file "simulate/out/_simulate.html"
html-validate-file "simulate/out/BEI.html"

echo shellcheck ...
shellcheck-files "*.sh"
shellcheck-files "script/*.sh"
shellcheck-files "script/curl/*.sh"
shellcheck-files "simulate/*.sh"

rm -rf test/_result.html

# /C/Users/xcg4444/bin/bats --tap test/*.bats
# C:\Users\info\bin\bats
# /home/markus/bin/bats
# /home/markus/test/test_helper/batscore/bin/bats'
echo bats ...
alias bats='/home/markus/test/test_helper/batscore/bin/bats'
#./bats --version
bats --version

#bats --verbose-run --tap --timing test/strategies.bats -x --gather-test-outputs-in ~/tmp

bats --tap --timing -p test/analyse.bats
bats --tap --timing -p test/averages.bats
bats --tap --timing -p test/functions.bats
bats --tap --timing -p test/simulate.bats
bats --tap --timing -p test/strategies.bats

# bats --tap -p test/analyse.bats
# bats --tap -p test/averages.bats
# bats --tap -p test/functions.bats
# bats --tap -p test/simulate.bats
# bats --tap -p test/strategies.bats

# Cleanup
rm -rf 30
rm -rf test/alarm/BEI.txt
rm -rf test/buy/BEI.txt

# Time measurement
END_TIME_MEASUREMENT=$(date +%s);
echo ""
echo $((END_TIME_MEASUREMENT-START_TIME_MEASUREMENT)) | awk '{print int($1/60)":"int($1%60)}'
echo "time elapsed."
