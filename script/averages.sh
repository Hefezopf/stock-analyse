#!/bin/bash

export LC_NUMERIC=C.UTF-8
#export LC_NUMERIC=en_US.UTF-8
#export LC_NUMERIC="en_US.UTF-8"

# MACD_12_26 function:
# Input: ${x}
# Output: MACD_LIST is comma separted list, lastMACDValue
MACD_12_26_OLD() {
    _averagePriceList12Param=$1
    _averagePriceList26Param=$2
    export MACD_LIST
    export lastMACDValue

    # Remove leading commas  
    averagePriceMACD12List=${_averagePriceList12Param:24:10000}  
    averagePriceMACD26List=${_averagePriceList26Param:52:10000}
    jj_index=0
    averagePriceMACD26List="${averagePriceMACD26List//,/ }"
    for value26 in $averagePriceMACD26List
    do
        index=$((14 + jj_index))
        averagePriceMACD12List="${averagePriceMACD12List//,/}"

        value12=$(echo "${averagePriceMACD12List}" | cut -d ' ' -f "$((index + 1))")

        jj_index=$((jj_index + 1))

        difference=$(echo "scale=2;$value12-$value26" | bc)
        difference=$(printf "%.2f" "$difference")

        # Ignore first incorrect number?!
        if [ "$jj_index" -eq 2 ]; then
            MACD_LIST="$MACD_LIST $difference, $difference,"
        fi
        if [ "$jj_index" -gt 2 ]; then
            MACD_LIST="$MACD_LIST $difference,"
        fi
    done
    difference=$(printf "%.2f" "$difference")
    lastMACDValue=$difference
    MACD_LIST=" , , , , , , , , , , , ,$MACD_LIST"      
}

MACD_12_26() {
    _averagePriceList12Param=$1
    _averagePriceList26Param=$2
    export MACD_LIST
    export lastMACDValue

    _macdNew=$(LC_ALL=C awk -v l12="$_averagePriceList12Param" -v l26="$_averagePriceList26Param" '
        BEGIN {
            # Kommas und Platzhalter entfernen, Werte in Arrays zerlegen
            gsub(/[ ,]+/, " ", l12); sub(/^ /, "", l12); split(l12, a12, " ")
            gsub(/[ ,]+/, " ", l26); sub(/^ /, "", l26); n26 = split(l26, a26, " ")

            for (j = 1; j <= n26; j++) {
                d = sprintf("%.2f", a12[14 + j] - a26[j])
                if (j == 2)      printf " %s, %s,", d, d   # wie im Original verdoppelt
                else if (j > 2)  printf " %s,", d          # j == 1 wird verworfen
            }
        }')

    MACD_LIST=" , , , , , , , , , , , ,${MACD_LIST}${_macdNew}"

    # letzten Wert aus der Liste holen, ohne weiteren Prozess
    _last=${_macdNew%,}
    lastMACDValue=${_last##* }

    # '..., 9, 14, 0, 9,'    
    lastMACDValue="${_macdNew%?}" # -> '..., 9, 14, 0, 9'  
    lastMACDValue="${lastMACDValue##*,}" # -> ' 9'
    lastMACDValue="${lastMACDValue:1}" # -> '9'       
}

# EMAverageOfDays function:
# Input: ${x}
# Output: averagePriceList is comma separted list
EMAverageOfDays_OLD() {
    _amountOfDaysParam=${1}
    _dataFileParam=${2}
    _quotesAsArrayParam=("$@") # all params are in this array!!!
    export averagePriceList

    averagePriceList=$(seq -s " ," "${_amountOfDaysParam}" | tr -d '[:digit:]')
    # shellcheck disable=SC2206
    _quotesAsArray=(${_quotesAsArrayParam[2]})
    i=0
    while [ "$i" -le $((100-_amountOfDaysParam)) ]; do
        if [ "$i" = 0 ]; then # Frist Loop
            ema=0
            ind=99
            while [ "$ind" -ge $((100-_amountOfDaysParam)) ]; do
                ema=$(echo "${_quotesAsArray[ind]} $ema" | awk '{print ($1 + $2)}')
                #ema=$(echo "scale=3;${_quotesAsArray[ind]} + $ema" | bc)
                ind=$((ind - 1))
            done
            ema=$(echo "$ema $_amountOfDaysParam" | awk '{print ($1 / $2)}')
            #ema=$(echo "scale=3;$ema / $_amountOfDaysParam" | bc)
        else
            #(B17*(2/(12+1))+C16*(1-(2/(12+1))))
            ind=$((100-i-_amountOfDaysParam))
            while [ "$ind" -ge $((100-i-_amountOfDaysParam)) ]; do
                # shellcheck disable=SC2086
                ema=$(echo "${_quotesAsArray[ind]} $ema" | awk '{print ($1*(2/('$_amountOfDaysParam'+1))+$2*(1-(2/('$_amountOfDaysParam'+1))))}')
                #ema=$(echo "scale=2;${_quotesAsArray[ind]} * (2/($_amountOfDaysParam+1)) + $ema * (1-(2/($_amountOfDaysParam+1)))" | bc)
                ind=$((ind - 1))
            done
        fi
        averagePriceList="$averagePriceList $ema,"
        i=$((i + 1))
    done
}

EMAverageOfDays() {
    _amountOfDaysParam=${1}
    # $2 (Datendatei) wird nicht benutzt; $3 enthält die Kurse als String
    export averagePriceList

    averagePriceList=$(LC_ALL=C awk -v n="$_amountOfDaysParam" -v q="$3" '
        function r(x) { return sprintf("%.6g", x) + 0 }   # wie print im Original (OFMT)
        BEGIN {
            split(q, a, " ")                  # a[1..100] entspricht Bash-Index 0..99
            k = 2 / (n + 1)

            for (i = 1; i < n; i++) printf " ,"   # Platzhalter wie seq | tr

            # Startwert: einfacher Durchschnitt der ältesten n Kurse
            sum = 0
            for (ind = 99; ind >= 100 - n; ind--) sum = r(sum + a[ind + 1])
            ema = r(sum / n)
            printf " %s,", ema

            # EMA-Rekursion Richtung neuere Kurse
            for (i = 1; i <= 100 - n; i++) {
                ind = 100 - i - n
                ema = r(a[ind + 1] * k + ema * (1 - k))
                printf " %s,", ema
            }
        }')
}

# AverageOfDays function:
# Input: ${x}
# Output: averagePriceList is comma separted list
AverageOfDays_OLD() {
    _amountOfDaysParam=$1
    _dataFileParam=$2
    export averagePriceList

    minusCommas=$((_amountOfDaysParam - 13)) # display from 14 on till 100
    averagePriceList=$(seq -s " ," "${minusCommas}" | tr -d '[:digit:]')

    i=0
    while [ "$i" -le $((100-_amountOfDaysParam)) ]; do
        headLines=$((100-i))
        averagePrice=$(head -n"$headLines" "$_dataFileParam" | tail -"$_amountOfDaysParam" | awk '{ sum += $1; } END { print sum/'"$_amountOfDaysParam"'; }')
        averagePriceList="$averagePriceList $averagePrice,"
        i=$((i + 1))
    done
}

AverageOfDays() {
    _amountOfDaysParam=$1
    _dataFileParam=$2
    export averagePriceList

    minusCommas=$((_amountOfDaysParam - 13)) # display from 14 on till 100

    averagePriceList=$(LC_ALL=C awk -v n="$_amountOfDaysParam" -v m="$minusCommas" '
        NR <= 100 { a[NR] = $1 }
        END {
            for (i = 1; i < m; i++) printf " ,"        # Platzhalter wie seq | tr
            for (i = 0; i <= 100 - n; i++) {
                sum = 0
                for (j = 101 - i - n; j <= 100 - i; j++) sum += a[j]
                printf " %s,", sum / n
            }
        }' "$_dataFileParam")
}

# RSIOfDays function:
# Input: ${x}
# Output: RSIQuoteList is comma separted list, beforeLastRSIQuoteRounded, RSIQuoteList
RSIOfDays_OLD() {
    _amountOfDaysParam=$1
    _dataFileParam=$2
    export RSIQuoteList
    export beforeLastRSIQuoteRounded

    lowestRSI=100
    RSIwinningDaysFile="$(mktemp -p "$TEMP_DIR")"
    RSIloosingDaysFile="$(mktemp -p "$TEMP_DIR")"
    RSIwinningDaysVar=""
    RSIloosingDaysVar=""
    i=1
    while [ "$i" -le 100 ]; do
        i=$((i + 1))
        diffLast2Prices=$(head -n$i "$_dataFileParam" | tail -2 | awk 'p{print p-$0}{p=$0}' )
        isNegativ=${diffLast2Prices:0:1}
        if [ "$isNegativ" = '-' ]; then
            withoutMinusSign=${diffLast2Prices:1:9}
            RSIloosingDaysVar="$RSIloosingDaysVar$withoutMinusSign\n"
            RSIwinningDaysVar=$RSIwinningDaysVar"0\n"
        else
            RSIwinningDaysVar="$RSIwinningDaysVar$diffLast2Prices\n"
            RSIloosingDaysVar=$RSIloosingDaysVar"0\n"
        fi
    done

    echo -e "$RSIloosingDaysVar" > "$RSIloosingDaysFile"
    sed -i '$ d' "$RSIloosingDaysFile"
    echo -e "$RSIwinningDaysVar" > "$RSIwinningDaysFile"
    sed -i '$ d' "$RSIwinningDaysFile"

    i=1
    while [ "$i" -le 100 ]; do
        # Fill with blank comma seperated data
        if [ $i -ge "$_amountOfDaysParam" ]; then # >= 14   
            RSIwinningDaysAvg=$(tail -"$i" "$RSIwinningDaysFile" | head -n"$_amountOfDaysParam" | awk '{ sum += $1; } END { print sum/'"$_amountOfDaysParam"'; }')
            RSIloosingDaysAvg=$(tail -"$i" "$RSIloosingDaysFile" | head -n"$_amountOfDaysParam" | awk '{ sum += $1; } END { print sum/'"$_amountOfDaysParam"'; }')
            if [ "$RSIloosingDaysAvg" = 0 ]; then
                RSIQuote=100
            else
                RSIQuote=$(echo "$RSIwinningDaysAvg $RSIloosingDaysAvg" | awk '{print 100-(100/(1+($1/$2)))}')
                # Slightly different algorithm, but almost see no difference?!
                #RSIQuote=$(echo "$RSIwinningDaysAvg" "$RSIloosingDaysAvg" | awk '{print 100*$1/($1+$2)}')
            fi
            beforeLastRSIQuoteRounded="$lastRSIQuoteRounded"
            lastRSIQuoteRounded=${RSIQuote%.*}
            if [ "$lastRSIQuoteRounded" -lt "$lowestRSI" ]; then
                lowestRSI="$lastRSIQuoteRounded"
            fi

            RSIQuoteList="$RSIQuoteList $lastRSIQuoteRounded,"
        fi
        i=$((i + 1))
    done
}

RSIOfDays() {
    _amountOfDaysParam=$1
    _dataFileParam=$2
    export RSIQuoteList
    export beforeLastRSIQuoteRounded

    IFS='|' read -r _rsiList lowestRSI lastRSIQuoteRounded beforeLastRSIQuoteRounded <<< "$(
        LC_ALL=C awk -v n="$_amountOfDaysParam" -v prev="$lastRSIQuoteRounded" '
        function r(x) { return sprintf("%.6g", x) + 0 }   # wie print im Original (OFMT)
        NR <= 101 { p[NR] = $1 }
        END {
            # Tagesdifferenz: neuer Kurs minus älterer Kurs (Zeile 1 = neuester)
            for (k = 1; k <= 100; k++) {
                d = r(p[k] - p[k + 1])
                if (d < 0) { l[k] = -d; w[k] = 0 }
                else       { w[k] = d;  l[k] = 0 }
            }

            lowest = 100; last = prev; before = prev
            for (i = n; i <= 100; i++) {
                sw = 0; sl = 0
                for (k = 101 - i; k <= 100 - i + n; k++) { sw += w[k]; sl += l[k] }
                aw = r(sw / n); al = r(sl / n)
                if (al == 0) q = 100
                else         q = int(r(100 - 100 / (1 + aw / al)))
                before = last; last = q
                if (q < lowest) lowest = q
                list = list " " q ","
            }
            printf "%s|%d|%s|%s\n", list, lowest, last, before
        }' "$_dataFileParam"
    )"

    RSIQuoteList="$RSIQuoteList$_rsiList"
}

# StochasticOfDays function:
# Input: ${x}
# Output: stochasticQuoteList is comma separted list, stochasticQuoteList
StochasticOfDays_OLD() {
    _amountOfDaysParam=$1
    _dataFileParam=$2
    export stochasticQuoteList

    stochasticFile="$(mktemp -p "$TEMP_DIR")"
    minusCommas=$((_amountOfDaysParam - 13)) # display from 14 on till 100
    stochasticQuoteList=$(seq -s " ," "${minusCommas}" | tr -d '[:digit:]') 

    i=0
    while [ "$i" -le $((100-_amountOfDaysParam)) ]; do
        headLines=$((100-i))
        head -n$headLines "$_dataFileParam" | tail -"$_amountOfDaysParam" > "$stochasticFile"
        lastStochasticRaw=$(head -n 1 "$stochasticFile")
        lowestStochasticRaw=$(sort -g "$stochasticFile" | head -n 1)
        highestStochasticRaw=$(sort -gr "$stochasticFile" | head -n 1)
        if awk 'BEGIN {exit !('"$highestStochasticRaw"' > '"$lowestStochasticRaw"')}'; then
            # Formula=((C – Ln )/( Hn – Ln )) * 100
            #lastStochasticQuote=$(echo "$lastStochasticRaw $lowestStochasticRaw $highestStochasticRaw" | awk '{print ( ($1 - $2) / ($3 - $2) ) * 100}')
            lastStochasticQuote=$(echo "scale=2;( ($lastStochasticRaw - $lowestStochasticRaw) / ($highestStochasticRaw - $lowestStochasticRaw) ) * 100" | bc)
        else
            lastStochasticQuote=100
        fi
        lastStochasticQuoteRounded=${lastStochasticQuote%.*}
        stochasticQuoteList="$stochasticQuoteList $lastStochasticQuoteRounded,"
        i=$((i + 1))
    done
}

StochasticOfDays() {
    _amountOfDaysParam=$1
    _dataFileParam=$2
    export stochasticQuoteList

    minusCommas=$((_amountOfDaysParam - 13)) # display from 14 on till 100
    stochasticQuoteList=$(seq -s " ," "${minusCommas}" | tr -d '[:digit:]')

    stochasticQuoteList+=$(LC_ALL=C awk -v n="$_amountOfDaysParam" '
        NR <= 100 { a[NR] = $1 }
        END {
            for (i = 0; i <= 100 - n; i++) {
                start = 101 - i - n          # erste Zeile des Fensters = "last"
                end   = 100 - i
                c = a[start]; lo = hi = c
                for (j = start + 1; j <= end; j++) {
                    if (a[j] < lo) lo = a[j]
                    if (a[j] > hi) hi = a[j]
                }
                # ((C - Ln) / (Hn - Ln)) * 100, auf ganze Zahl abgeschnitten
                q = (hi > lo) ? int((c - lo) / (hi - lo) * 100 + 1e-9) : 100
                printf " %d,", q
            }
        }' "$_dataFileParam")

    # '..., 9, 14, 0, 9,'
    lastStochasticQuoteRounded="${stochasticQuoteList%?}" # -> '..., 9, 14, 0, 9'   
    lastStochasticQuoteRounded="${lastStochasticQuoteRounded##*,}" # -> ' 9'
    lastStochasticQuoteRounded="${lastStochasticQuoteRounded:1}" # -> '9'
}