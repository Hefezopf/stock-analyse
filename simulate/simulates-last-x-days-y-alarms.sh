#!/bin/bash

# This script simulates buy candidates.
# Call: simulate/simulates-last-x-days-y-alarms.sh SYMBOL
# 1. Parameter: SYMBOLS - List of stock symbols like: 'BEI ALV BAS ...'
# 2. Parameter: LAST_DAYS: Consider the last X days; like 3
# 3. Parameter: ALARM_CHARS: How much alarm characters; like 35
# Call example: ./simulate/simulates-last-x-days-y-alarms.sh 'BEI HLE GZF TNE5' 3 35
# then: "Call: ./simulate/simulates-last-x-days-y-alarms-open-in-chrome.sh (in Clipboard)"

# Import
# shellcheck disable=SC1091
. script/constants.sh
. script/functions.sh

START_TIME_MEASUREMENT=$(date +%s);

# Parameter
symbolsParam=$(echo "$1" | tr '[:lower:]' '[:upper:]')
lastDaysParam=$2
alarmCharactersParam=$3

recommendedPattern="+5R"
highlyRecommendedPattern="+6R"
stronglyRecommendedPattern="+7R"

if { [ -z "$symbolsParam" ] || [ -z "$lastDaysParam" ] || [ -z "$alarmCharactersParam" ]; } then
  echo "Error: Not all parameters specified!"
  echo "Call: sh ./simulate/simulates-last-x-days-y-alarms.sh SYMBOL LAST_DAYS ALARM_CHARS"
  echo "Example: sh ./simulate/simulates-last-x-days-y-alarms.sh 'BEI HLE GZF TNE5' 3 35"
  exit 1
fi

mkdir -p "$TEMP_DIR/config"
cp "$TICKER_NAME_ID_FILE" "$TEMP_DIR/config"

rm -f ./simulate/simulates-last-x-days-y-alarms-open-in-chrome.sh

countSymbols=$(echo "$symbolsParam" | awk -F" " '{print NF-1}')
countSymbols=$((countSymbols + 1))
echo ""
echo "# SA Screen last X days, with minimum Y alarms"
echo ""
echo "Symbols ($countSymbols)"

cp "$SIM_LAST_ALARMS_HTML_FILE" "$SIM_LAST_ALARMS_OLD_HTML_FILE"
rm -rf "$SIM_LAST_ALARMS_HTML_FILE"
HTML_FILE_HEADER="<!DOCTYPE html><html lang='en'>
<head>
<meta charset='utf-8'>
<meta http-equiv='cache-control' content='no-cache, no-store, must-revalidate'>
<meta http-equiv='pragma' content='no-cache'>
<meta http-equiv='expires' content='0'>
<link rel='icon' type='image/x-icon' href='favicon.ico'>
<title>Screen last alarms</title>

<style type='text/css'>
/* iPhone 3 */
@media only screen and (min-device-width: 320px) and (max-device-height: 480px) and (-webkit-device-pixel-ratio: 1) {
    body > div {
        font-size:xx-large;
    }
}
        
/* iPhone 4 */
@media only screen and (min-device-width: 320px) and (max-device-height: 480px) and (-webkit-device-pixel-ratio: 2) {
    body > div {
        font-size:xx-large;
    }
}

/* iPhone 5 */
@media only screen and (min-device-width: 320px) and (max-device-height: 568px) and (-webkit-device-pixel-ratio: 2) {
    body > div {
        font-size:xx-large;
    }
}

/* iPhone 6, 6s, 7, 8 */
@media only screen and (min-device-width: 375px) and (max-device-height: 667px) and (-webkit-device-pixel-ratio: 2) {
    body > div {
        font-size:xx-large;
    }
}
    
/* iPhone 6+, 6s+, 7+, 8+ */
@media only screen and (min-device-width: 414px) and (max-device-height: 736px) and (-webkit-device-pixel-ratio: 3) { 
    body > div {
        font-size:xx-large;
    }
}

/* iPhone X, XS, 11 Pro, 12 Mini */
@media only screen and (min-device-width: 375px) and (max-device-height: 812px) and (-webkit-device-pixel-ratio: 3) {
    body > div {
        font-size:xx-large;
    }
}

/* iPhone 12 Pro, 14 Mini (Meines 2023) */
@media only screen and (min-device-width: 390px) and (max-device-height: 844px) and (-webkit-device-pixel-ratio: 3) {
    body > div {
        width: 25em;
        font-size:xx-large;
    }
}

/* iPhone XR, 11 */
@media only screen and (min-device-width: 414px) and (max-device-height: 896px) and (-webkit-device-pixel-ratio: 2) {
    body > div {
        font-size:xx-large;
    }
}
    
/* iPhone XS Max, 11 Pro Max */
@media only screen and (min-device-width: 414px) and (max-device-height: 896px) and (-webkit-device-pixel-ratio: 3) {
    body > div {
        font-size:xx-large;
    }
}

/* iPhone 12 Pro Max */
@media only screen and (min-device-width: 428px) and (max-device-height: 926px) and (-webkit-device-pixel-ratio: 3) {
    body > div {
        font-size:xx-large;
    }
}

/* iPhone 16 (Meines 09/2024) */
@media only screen and (min-device-width: 393px) and (max-device-height: 852px) and (-webkit-device-pixel-ratio: 3) {
    body {
        font-size:310%;
        /* background: pink; */
    }
}

/* Safari */
@-webkit-keyframes spin {
  0% { -webkit-transform: rotate(0deg); }
  100% { -webkit-transform: rotate(360deg); }
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}
</style>

</head>
<body>
<script>var linkMap = new Map();</script>
<script src='_result.js'></script>
<div>"
# shellcheck disable=SC2129
echo "$HTML_FILE_HEADER" >> "$SIM_LAST_ALARMS_HTML_FILE"

Out "# SA Screen" "$SIM_LAST_ALARMS_HTML_FILE"
Out "###########" "$SIM_LAST_ALARMS_HTML_FILE"
Out "" "$SIM_LAST_ALARMS_HTML_FILE"
Out "# Parameter" "$SIM_LAST_ALARMS_HTML_FILE"

SymbolsParamShortened "$symbolsParam"
Out "Symbols ($countSymbols): $SYMBOLS_PARAM_SHORTENED" "$SIM_LAST_ALARMS_HTML_FILE"

{       
    echo "Days: '$lastDaysParam'<br>"
    echo "Alarms: '$alarmCharactersParam'<br><br>"
    echo "<button id='intervalSectionButtonOpenAll' style='font-size:x-large; height: 60px; width: 150px;' type='button' onclick='javascript:doOpenAllInTab()'>Open All</button>"
    echo "<br><br># Screening Results<br><br>"

} >> "$SIM_LAST_ALARMS_HTML_FILE"

ARRAY_SYMBOL_RECOMMENDED=()
ARRAY_NAME_RECOMMENDED=()
ARRAY_NOTATION_ID_RECOMMENDED=()

ARRAY_SYMBOL_HIGHLY_RECOMMENDED=()
ARRAY_NAME_HIGHLY_RECOMMENDED=()
ARRAY_NOTATION_ID_HIGHLY_RECOMMENDED=()

ARRAY_SYMBOL_STRONGLY_RECOMMENDED=()
ARRAY_NAME_STRONGLY_RECOMMENDED=()
ARRAY_NOTATION_ID_STRONGLY_RECOMMENDED=()

ARRAY_SYMBOL_X_Y_DAYS_RECOMMENDED=()
ARRAY_NAME_X_Y_DAYS_RECOMMENDED=()
ARRAY_NOTATION_ID_X_Y_DAYS_RECOMMENDED=()

# Simulate stocks for each symbol
for symbol in $symbolsParam
do
    if [ "${symbol::1}" = '*' ]; then
        symbol="${symbol:1:7}"
    fi

    # Check for newly added symbols in data.txt. Skip analyses, becauce less data
    uniqQuotes=$(awk '{print $2}' data/"$symbol".txt | uniq -c)
    if [ "${#uniqQuotes}" -lt "$UNIQ_QUOTES_COUNT" ]; then # Normal count is about 1300 chars
        echo ""
        echo "--> ${symbol}: Skip simulatation because -lt $UNIQ_QUOTES_COUNT chars!"
        continue
    fi

    minRange=$((88-lastDaysParam))
    # shellcheck disable=SC2002
    lastAlarms=$(cat alarm/"$symbol".txt | cut -f "$minRange"-87 -d ',')
    vorzeichen="${lastAlarms: -2 : -1}"

    # shellcheck disable=SC2002
    veryLastAlarm=$(cat alarm/"$symbol".txt | cut -f 87-87 -d ',')
    isVeryLastAlarm=false
    if [ "${veryLastAlarm#*"$stronglyRecommendedPattern"}" != "$veryLastAlarm" ]; then # Check if veryLastAlarm is matching
        isVeryLastAlarm=true
        echo "---> isVeryLastAlarm: $symbol: $stronglyRecommendedPattern found in $veryLastAlarm"
    fi

    if [ "$isVeryLastAlarm" = true ] || [ "${#lastAlarms}" -gt "$alarmCharactersParam" ] && [ "$vorzeichen" = '+' ]; then # Check if lastAlarms are large enough && if lastAlarms buying values
        #lineFromTickerFile=$(grep -m1 -P "^$symbol\t" "$TICKER_NAME_ID_FILE_MEM")
        lineFromTickerFile=$(awk -F '\t' -v s="$symbol" '$1 == s {print; exit}' "$TICKER_NAME_ID_FILE_MEM")

        # Market Cap
        marketCapFromFile=$(echo "$lineFromTickerFile" | cut -f 4)
        asset_type=$(echo "$lineFromTickerFile" | cut -f 9)
        if [ "$marketCapFromFile" = '?' ] && [ "$asset_type" = 'STOCK' ]; then # lowMarketCap
            #linkBackgroundColor="$MOCCASIN" # TODO GANZES IF KANN WEG!
            echo ""
            echo "--> ${symbol}: No Alarm for low Market Cap!"
            echo ""
            continue
        fi

        symbolName=$(echo "$lineFromTickerFile" | cut -f 2)
        ID_NOTATION=$(echo "$lineFromTickerFile" | cut -f 3)
        echo "$symbol $symbolName last '$lastDaysParam' alarms: $lastAlarms" # Sample -> last 3 Alarms: 'C+5R+6S+M+','C+5R+6S+M+','C+5R+6S+M+'
        echo "start chrome https://htmlpreview.github.io/?https://github.com/Hefezopf/stock-analyse/blob/main/simulate/out/$symbol.html" >> ./simulate/simulates-last-x-days-y-alarms-open-in-chrome.sh
        echo "<script>linkMap.set('$symbol', 'https://htmlpreview.github.io/?https://github.com/Hefezopf/stock-analyse/blob/main/simulate/out/""$symbol"".html'); // Open in Tab </script>" >> "$SIM_LAST_ALARMS_HTML_FILE"

        # Recommended
        #test "${lastAlarms#*"$recommendedPattern"}" != "$lastAlarms" && echo "--> Highly recommended $symbol $symbolName: $recommendedPattern found in $lastAlarms"
        if [ "${lastAlarms#*"$recommendedPattern"}" != "$lastAlarms" ]; then
            echo "-> Recommended $symbol $symbolName: $recommendedPattern found in $lastAlarms"
            ARRAY_SYMBOL_RECOMMENDED+=("$symbol")
            ARRAY_NAME_RECOMMENDED+=("$symbolName")
            ARRAY_NOTATION_ID_RECOMMENDED+=("$ID_NOTATION")
        # Highly recommended
        #test "${lastAlarms#*"$highlyRecommendedPattern"}" != "$lastAlarms" && echo "--> Highly recommended $symbol $symbolName: $highlyRecommendedPattern found in $lastAlarms"
        elif [ "${lastAlarms#*"$highlyRecommendedPattern"}" != "$lastAlarms" ]; then
            echo "--> Highly recommended $symbol $symbolName: $highlyRecommendedPattern found in $lastAlarms"
            ARRAY_SYMBOL_HIGHLY_RECOMMENDED+=("$symbol")
            ARRAY_NAME_HIGHLY_RECOMMENDED+=("$symbolName")
            ARRAY_NOTATION_ID_HIGHLY_RECOMMENDED+=("$ID_NOTATION")
        # Strongly recommended
        #test "${lastAlarms#*"$stronglyRecommendedPattern"}" != "$lastAlarms" && echo "--> Highly recommended $symbol $symbolName: $stronglyRecommendedPattern found in $lastAlarms"
        elif [ "${lastAlarms#*"$stronglyRecommendedPattern"}" != "$lastAlarms" ]; then
            echo "---> Strongly recommended $symbol $symbolName: $stronglyRecommendedPattern found in $lastAlarms"
            ARRAY_SYMBOL_STRONGLY_RECOMMENDED+=("$symbol")
            ARRAY_NAME_STRONGLY_RECOMMENDED+=("$symbolName")
            ARRAY_NOTATION_ID_STRONGLY_RECOMMENDED+=("$ID_NOTATION")

        # '35' Alarms within the last '3' days
        else
            echo "---> 'x' Alarms within the last 'y' days $symbol $symbolName: $stronglyRecommendedPattern found in $lastAlarms"
            ARRAY_SYMBOL_X_Y_DAYS_RECOMMENDED+=("$symbol")
            ARRAY_NAME_X_Y_DAYS_RECOMMENDED+=("$symbolName")
            ARRAY_NOTATION_ID_X_Y_DAYS_RECOMMENDED+=("$ID_NOTATION")
        fi        
    fi
done

# Output Strongly recommended
for i in "${!ARRAY_SYMBOL_STRONGLY_RECOMMENDED[@]}"; do
    echo "->${ARRAY_SYMBOL_STRONGLY_RECOMMENDED[i]}"
    echo "-->${ARRAY_NAME_STRONGLY_RECOMMENDED[i]}"
    echo "-->${ARRAY_NOTATION_ID_STRONGLY_RECOMMENDED[i]}"
    lineFromTickerFile=$(grep -m1 -P "^${ARRAY_SYMBOL_STRONGLY_RECOMMENDED[i]}\t" "$TICKER_NAME_ID_FILE_MEM")
    asset_type=$(echo "$lineFromTickerFile" | cut -f 9)
    WriteComdirectUrlAndStoreFileList "$SIM_LAST_ALARMS_HTML_FILE" "${ARRAY_SYMBOL_STRONGLY_RECOMMENDED[i]}" "${ARRAY_NAME_STRONGLY_RECOMMENDED[i]}" "$BLACK" "" "" "$MEDIUMSEAGREEN_3" "/simulate" "${ARRAY_NOTATION_ID_STRONGLY_RECOMMENDED[i]}"
done

# Output Highly recommended
for i in "${!ARRAY_SYMBOL_HIGHLY_RECOMMENDED[@]}"; do
    echo "->${ARRAY_SYMBOL_HIGHLY_RECOMMENDED[i]}"
    echo "-->${ARRAY_NAME_HIGHLY_RECOMMENDED[i]}"
    echo "-->${ARRAY_NOTATION_ID_HIGHLY_RECOMMENDED[i]}"
    lineFromTickerFile=$(grep -m1 -P "^${ARRAY_SYMBOL_HIGHLY_RECOMMENDED[i]}\t" "$TICKER_NAME_ID_FILE_MEM")
    asset_type=$(echo "$lineFromTickerFile" | cut -f 9)    
    WriteComdirectUrlAndStoreFileList "$SIM_LAST_ALARMS_HTML_FILE" "${ARRAY_SYMBOL_HIGHLY_RECOMMENDED[i]}" "${ARRAY_NAME_HIGHLY_RECOMMENDED[i]}" "$BLACK" "" "" "$MEDIUMSEAGREEN_2" "/simulate" "${ARRAY_NOTATION_ID_HIGHLY_RECOMMENDED[i]}"
done

# Output Recommended ARRAY
for i in "${!ARRAY_SYMBOL_RECOMMENDED[@]}"; do
    echo "->${ARRAY_SYMBOL_RECOMMENDED[i]}"
    echo "-->${ARRAY_NAME_RECOMMENDED[i]}"
    echo "-->${ARRAY_NOTATION_ID_RECOMMENDED[i]}"
    lineFromTickerFile=$(grep -m1 -P "^${ARRAY_SYMBOL_RECOMMENDED[i]}\t" "$TICKER_NAME_ID_FILE_MEM")
    asset_type=$(echo "$lineFromTickerFile" | cut -f 9)
    WriteComdirectUrlAndStoreFileList "$SIM_LAST_ALARMS_HTML_FILE" "${ARRAY_SYMBOL_RECOMMENDED[i]}" "${ARRAY_NAME_RECOMMENDED[i]}" "$BLACK" "" "" "$MEDIUMSEAGREEN_1" "/simulate" "${ARRAY_NOTATION_ID_RECOMMENDED[i]}"
done

# Output 'x' Alarms within the last 'y' days ARRAY
for i in "${!ARRAY_SYMBOL_X_Y_DAYS_RECOMMENDED[@]}"; do
    echo "->${ARRAY_SYMBOL_X_Y_DAYS_RECOMMENDED[i]}"
    echo "-->${ARRAY_NAME_X_Y_DAYS_RECOMMENDED[i]}"
    echo "-->${ARRAY_NOTATION_ID_X_Y_DAYS_RECOMMENDED[i]}"
    lineFromTickerFile=$(grep -m1 -P "^${ARRAY_SYMBOL_X_Y_DAYS_RECOMMENDED[i]}\t" "$TICKER_NAME_ID_FILE_MEM")
    asset_type=$(echo "$lineFromTickerFile" | cut -f 9)
    WriteComdirectUrlAndStoreFileList "$SIM_LAST_ALARMS_HTML_FILE" "${ARRAY_SYMBOL_X_Y_DAYS_RECOMMENDED[i]}" "${ARRAY_NAME_X_Y_DAYS_RECOMMENDED[i]}" "$BLACK" "" "" "$WHITE" "/simulate" "${ARRAY_NOTATION_ID_X_Y_DAYS_RECOMMENDED[i]}"
done

{
    echo "<br><br># Legend"
    echo "<br><span style='background:$MEDIUMSEAGREEN_3; color:black'>Strongly recommended: '$stronglyRecommendedPattern'</span>"
    echo "<br><span style='background:$MEDIUMSEAGREEN_2; color:black'>Highly recommended: '$highlyRecommendedPattern'</span>"
    echo "<br><span style='background:$MEDIUMSEAGREEN_1; color:black'>Recommended: '$recommendedPattern'</span>"
    echo "<br><span style='background:$WHITE; color:black'>'$alarmCharactersParam' Alarms within the last '$lastDaysParam' days</span>"
} >> "$SIM_LAST_ALARMS_HTML_FILE"

GetCreationDate
# shellcheck disable=SC2154
echo "<br>Good Luck! $creationDate" >> "$SIM_LAST_ALARMS_HTML_FILE"
echo "<br><br><br><br></div>
<script>
// Open all in Tabs
function doOpenAllInTab() {
    for (let [key, value] of Array.from(linkMap).reverse()) {
    //for (let [key, value] of linkMap) {
        window.open(value, '_blank');
    }
}
</script>
</body></html>" >> "$SIM_LAST_ALARMS_HTML_FILE"
echo ""

if [ ! "$UNAME_O" = "$UNAME_O_GNU_LINUX" ]; then # GNU/Linux (GitHub), GNU/Linux (bash Mint) or Msys (bash Win)
    echo "./simulate/simulates-last-x-days-y-alarms-open-in-chrome.sh" | clip
    echo "Call: ./simulate/simulates-last-x-days-y-alarms-open-in-chrome.sh (in Clipboard)"
fi

if [ "$UNAME_O" = "$UNAME_O_GNU_LINUX" ]; then # GNU/Linux (GitHub), GNU/Linux (bash Mint) or Msys (bash Win)
    echo "file:///media/markus/BigBerta/code/stock-analyse/$SIM_LAST_ALARMS_HTML_FILE"
else
    echo "file:///C:/code/stock-analyse/$SIM_LAST_ALARMS_HTML_FILE"    
fi
echo "https://htmlpreview.github.io/?https://github.com/Hefezopf/stock-analyse/blob/main/$SIM_LAST_ALARMS_HTML_FILE" 

rm -rf "$TEMP_DIR"/config

# Time measurement
END_TIME_MEASUREMENT=$(date +%s);
echo ""
echo $((END_TIME_MEASUREMENT-START_TIME_MEASUREMENT)) | awk '{print int($1/60)":"int($1%60)}'
echo "time elapsed."
