#!/bin/bash

# StrategieUnderratedNewLow function:
# Strategie: New Low (N)
# Input: ${x}
# Output: resultStrategieUnderratedNewLow
StrategieUnderratedNewLow_OLD() { 
    _count=$1
    _commaPriceList=$2
    _lastQuote=$3
    _beforeLastQuote=$4
    _outResultFileParam=$5
    _symbolParam=$6
    _symbolNameParam=$7
    _markerOwnStockParam=$8
    _idNotationParam="$9"
    export resultStrategieUnderratedNewLow=""

    newLow="$(echo "$_lastQuote < $_beforeLastQuote" | bc)"
    if [ "$newLow" = 1 ]; then
        i=85 # not last and not beforeLast!
        howManyValues=$((86-_count))
        while [ "$i" -ge $howManyValues ]; do
            # shellcheck disable=SC2086,SC2027
            valueNewLow=$(echo ""$_commaPriceList"" | cut -f$i -d ",")
            conditionNewLow=$(echo "$_lastQuote" "$valueNewLow" | awk '{if ($1 < $2) print "true"; else print "false"}')
            if [ "$conditionNewLow" = false ]; then
                break;
            fi
            i=$((i - 1))
        done

        if [ "$conditionNewLow" = true ]; then
            alarmAbbrevValue="N+"$alarmAbbrevValue
            reasonPrefix="Buy: New $_count days Low (N)"
            resultStrategieUnderratedNewLow="$reasonPrefix"
            echo "$resultStrategieUnderratedNewLow"
            # shellcheck disable=SC2154
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

StrategieUnderratedNewLow() { 
    _count=$1
    _commaPriceList=$2
    _lastQuote=$3
    _beforeLastQuote=$4
    _outResultFileParam=$5
    _symbolParam=$6
    _symbolNameParam=$7
    _markerOwnStockParam=$8
    _idNotationParam="$9"
    export resultStrategieUnderratedNewLow=""

    # Neues Tief: letzter Kurs < vorletzter Kurs UND < alle Kurse der Felder 85 bis (86-count)
    if LC_ALL=C awk -v last="$_lastQuote" -v before="$_beforeLastQuote" \
                    -v n="$_count" -v list="$_commaPriceList" '
        BEGIN {
            if (!(last + 0 < before + 0)) exit 1
            split(list, a, ",")                  # a[i] entspricht cut -f i
            low = 86 - n
            if (low > 85) exit 1                 # Schleife wäre im Original nie gelaufen
            for (i = 85; i >= low; i--)
                if (!(last + 0 < a[i] + 0)) exit 1
            exit 0
        }'; then
        alarmAbbrevValue="N+"$alarmAbbrevValue
        reasonPrefix="Buy: New $_count days Low (N)"
        resultStrategieUnderratedNewLow="$reasonPrefix"
        echo "$resultStrategieUnderratedNewLow"
        # shellcheck disable=SC2154
        WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
    fi
}

# StrategieOverratedStochasticWhenOwn function:
# Overrated Stochastic when own stock
# Strategie: Stochastic Own (O)
# Input: ${x}
# Output: resultStrategieOverratedStochasticWhenOwn
StrategieOverratedStochasticWhenOwn() { 
    _highStochValueParam=$1
    _lastStochParam=$2
    _outResultFileParam=$3
    _symbolParam=$4
    _symbolNameParam=$5
    _markerOwnStockParam=$6
    _idNotationParam="$7"
    export resultStrategieOverratedStochasticWhenOwn=""

    if [ "$_lastStochParam" -gt "$_highStochValueParam" ] && [ "$_markerOwnStockParam" = '*' ]; then
        alarmAbbrevValue="O-"$alarmAbbrevValue
        reasonPrefix="Sell: Stochastic Own (O)"
        resultStrategieOverratedStochasticWhenOwn="$reasonPrefix"
        echo "$resultStrategieOverratedStochasticWhenOwn"
        WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
    fi
}

# StrategieOverratedDivergenceRSI function:
# Divergence RSI
# Strategie: RSI divergence (D)
# Input: ${x}
# Output: resultStrategieOverratedDivergenceRSI
StrategieOverratedDivergenceRSI() { 
    _highRSIValueParam=$1
    _outResultFileParam=$2
    _symbolParam=$3
    _symbolNameParam=$4
    _markerOwnStockParam=$5
    _lastMACDParam=$6
    _lastQuoteParam=$7
    _beforeLastQuoteParam=$8
    _lastRSIParam=$9
    _beforeLastRSIParam=${10} # 10th and more need {}
    _idNotationParam=${11} # 10th and more need {}
    export resultStrategieOverratedDivergenceRSI=""

#reasonPrefix=""
    isMACDNegativ=${_lastMACDParam:0:1}
    if [ "$_lastRSIParam" -gt "$_highRSIValueParam" ] && [ "$isMACDNegativ" != '-' ]; then
        newHigh=$(echo "$_lastQuoteParam" "$_beforeLastQuoteParam" | awk '{if ($1 > $2) print "true"}')
        if [ "$newHigh" = true ] && [ "$_lastRSIParam" -le "$_beforeLastRSIParam" ]; then
            alarmAbbrevValue="D-"$alarmAbbrevValue
            reasonPrefix="Sell: RSI Divergence (D)"
            resultStrategieOverratedDivergenceRSI="$reasonPrefix"
            echo "$resultStrategieOverratedDivergenceRSI"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieUnderratedDivergenceRSI function:
# Divergence RSI
# Strategie: RSI divergence (D)
# Input: ${x}
# Output: resultStrategieUnderratedDivergenceRSI
StrategieUnderratedDivergenceRSI() { 
    _lowRSIValueParam=$1
    _outResultFileParam=$2
    _symbolParam=$3
    _symbolNameParam=$4
    _markerOwnStockParam=$5
    _lastMACDParam=$6
    _lastQuoteParam=$7
    _beforeLastQuoteParam=$8
    _lastRSIParam=$9
    _lowestRSIParam=${10} # 10th and more need {}
    _conditionNewLowParam=${11} # 10th and more need {}
    _idNotationParam=${12} # 10th and more need {}
    export resultStrategieUnderratedDivergenceRSI=""

#reasonPrefix=""
    isMACDNegativ=${_lastMACDParam:0:1}
    if [ "$isMACDNegativ" = '-' ] && [ "$_conditionNewLowParam" = true ] && [ "$_lastRSIParam" -ge "$_lowestRSIParam" ]; then
        alarmAbbrevValue="D+"$alarmAbbrevValue
        reasonPrefix="Buy: RSI Divergence (D)"
        resultStrategieUnderratedDivergenceRSI="$reasonPrefix"
        echo "$resultStrategieUnderratedDivergenceRSI"
        WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
    fi
}

# StrategieByTendency function:
# Strategie: last quote in relation to tendency
# Input: ${x}
# Output: resultStrategieByTendency
StrategieByTendency() {
    _lastPriceParam=$1
    _tendencyParam=$2
    _percentageFactorParam=$3 # 1.01
    _lastAverage95Param=$4
    _outResultFileParam=$5
    _symbolParam=$6
    _symbolNameParam=$7
    _markerOwnStockParam=$8
    _idNotationParam="$9"
    export resultStrategieByTendency=""

    if [ "$_tendencyParam" = "$RISING" ]; then
        # 0 times _percentageFactorParam
        if awk 'BEGIN {exit !('"$_lastPriceParam"' < '"$_lastAverage95Param"')}'; then
            alarmAbbrevValue=T+$alarmAbbrevValue
            reasonPrefix="Buy: Low Quote by Tendency (T)"
            resultStrategieByTendency="$reasonPrefix: $_lastPriceParam€ is under Avg95 $_lastAverage95Param€ with Tendency $_tendencyParam"
            echo "$resultStrategieByTendency"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
        # 10 times _percentageFactorParam
        _percentagePowOf=$(echo "$_percentageFactorParam 10" | awk '{print $1 ^ $2}')
        _valueWithFactor=$(echo "$_percentagePowOf $_lastAverage95Param" | awk '{print $1 * $2}')
        if awk 'BEGIN {exit !('"$_lastPriceParam"' > '"$_valueWithFactor"')}'; then
            alarmAbbrevValue=T-$alarmAbbrevValue
            reasonPrefix="Sell: High Quote by Tendency (T)"
            resultStrategieByTendency="$reasonPrefix: $_lastPriceParam€ is over Avg95 $_lastAverage95Param€ with Tendency $_tendencyParam"
            echo "$resultStrategieByTendency"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    elif [ "$_tendencyParam" = "$LEVEL" ]; then
        # 3 times _percentageFactorParam
        _percentagePowOf=$(echo "$_percentageFactorParam 3" | awk '{print $1 ^ $2}')
        _valueWithFactor=$(echo "$_percentagePowOf $_lastAverage95Param" | awk '{print $1 * $2}')
        if awk 'BEGIN {exit !('"$_lastPriceParam"' > '"$_valueWithFactor"')}'; then
            alarmAbbrevValue=T-$alarmAbbrevValue
            reasonPrefix="Sell: High Quote by Tendency (T)"
            resultStrategieByTendency="$reasonPrefix: $_lastPriceParam€ is over Avg95 $_lastAverage95Param€ with Tendency $_tendencyParam"
            echo "$resultStrategieByTendency"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
        _valueWithFactor=$(echo "$_percentagePowOf $_lastPriceParam" | awk '{print $1 * $2}')
        if awk 'BEGIN {exit !('"$_valueWithFactor"' < '"$_lastAverage95Param"')}'; then
            alarmAbbrevValue=T+$alarmAbbrevValue
            reasonPrefix="Buy: Low Quote by Tendency (T)"
            resultStrategieByTendency="$reasonPrefix: $_lastPriceParam€ is under Avg95 $_lastAverage95Param€ with Tendency $_tendencyParam"
            echo "$resultStrategieByTendency"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    elif [ "$_tendencyParam" = "$FALLING" ]; then
        # 0 times _percentageFactorParam
        if awk 'BEGIN {exit !('"$_lastPriceParam"' > '"$_lastAverage95Param"')}'; then
            alarmAbbrevValue=T-$alarmAbbrevValue
            reasonPrefix="Sell: High Quote by Tendency (T)"
            resultStrategieByTendency="$reasonPrefix: $_lastPriceParam€ is over Avg95 $_lastAverage95Param€ with Tendency $_tendencyParam"
            echo "$resultStrategieByTendency"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
        # 10 times _percentageFactorParam
        _percentagePowOf=$(echo "$_percentageFactorParam 10" | awk '{print $1 ^ $2}')
        _valueWithFactor=$(echo "$_percentagePowOf $_lastPriceParam" | awk '{print $1 * $2}')
        if awk 'BEGIN {exit !('"$_valueWithFactor"' < '"$_lastAverage95Param"')}'; then
            alarmAbbrevValue=T+$alarmAbbrevValue
            reasonPrefix="Buy: Low Quote by Tendency (T)"
            resultStrategieByTendency="$reasonPrefix: $_lastPriceParam€ is under Avg95 $_lastAverage95Param€ with Tendency $_tendencyParam"
            echo "$resultStrategieByTendency"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieOverratedXHighRSI function:
# At least 3 high values out of 7 and one of the last 3 must be over. List of 87 comma seperated values
# Strategie: High RSI X last values over highRSIValue
# Input: ${x}
# Output: resultStrategieOverratedXHighRSI
StrategieOverratedXHighRSI() {
    _highRSIValueParam=$1
    _RSIQuoteListParam=$2
    _outResultFileParam=$3
    _symbolParam=$4
    _symbolNameParam=$5
    _markerOwnStockParam=$6
    _idNotationParam="$7"
    export resultStrategieOverratedXHighRSI=""

    if [ "${#_RSIQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        value_81=$(echo "$_RSIQuoteListParam" | cut -f 81 -d ',')
        value_82=$(echo "$_RSIQuoteListParam" | cut -f 82 -d ',')
        value_83=$(echo "$_RSIQuoteListParam" | cut -f 83 -d ',')
        value_84=$(echo "$_RSIQuoteListParam" | cut -f 84 -d ',')
        value_85=$(echo "$_RSIQuoteListParam" | cut -f 85 -d ',')
        value_86=$(echo "$_RSIQuoteListParam" | cut -f 86 -d ',')
        value_87=$(echo "$_RSIQuoteListParam" | cut -f 87 -d ',')
        countHighRSI=0
        oneOfTheLastRSIHigh=0
        if [ "$value_87" -gt "$_highRSIValueParam" ]; then
            countHighRSI=$((countHighRSI + 1))
            oneOfTheLastRSIHigh=1
        fi
        if [ "$value_86" -gt "$_highRSIValueParam" ]; then
            countHighRSI=$((countHighRSI + 1))
            oneOfTheLastRSIHigh=1
        fi
        if [ "$value_85" -gt "$_highRSIValueParam" ]; then
            countHighRSI=$((countHighRSI + 1))
        fi
        if [ "$value_84" -gt "$_highRSIValueParam" ]; then
            countHighRSI=$((countHighRSI + 1))
        fi
        if [ "$value_83" -gt "$_highRSIValueParam" ]; then
            countHighRSI=$((countHighRSI + 1))
        fi
        if [ "$value_82" -gt "$_highRSIValueParam" ]; then
            countHighRSI=$((countHighRSI + 1))
        fi
        if [ "$value_81" -gt "$_highRSIValueParam" ]; then
            countHighRSI=$((countHighRSI + 1))
        fi
        # At least 3 high values out of 7 and one of the last 3 must be over
        if [ "$countHighRSI" -ge 3 ] && [ "$oneOfTheLastRSIHigh" = 1 ]; then
            alarmAbbrevValue=$countHighRSI"R-"$alarmAbbrevValue
            reasonPrefix="Sell: High $countHighRSI last RSI (R)"
            resultStrategieOverratedXHighRSI="$reasonPrefix: $countHighRSI last quotes over level"
            echo "$resultStrategieOverratedXHighRSI"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieUnderratedXLowRSI function:
# At least 3 low values out of 7 and one of the last 3 must be under. List of 87 comma seperated values
# Strategie: Low RSI X last values under lowRSIValue
# Input: ${x}
# Output: resultStrategieUnderratedXLowRSI
StrategieUnderratedXLowRSI_OLD() { 
    _lowRSIValueParam=$1
    _RSIQuoteListParam=$2 
    _outResultFileParam=$3
    _symbolParam=$4
    _symbolNameParam=$5
    _markerOwnStockParam=$6
    _idNotationParam="$7"
    export resultStrategieUnderratedXLowRSI=""

    if [ "${#_RSIQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        value_81=$(echo "$_RSIQuoteListParam" | cut -f 81 -d ',')
        value_82=$(echo "$_RSIQuoteListParam" | cut -f 82 -d ',')
        value_83=$(echo "$_RSIQuoteListParam" | cut -f 83 -d ',')
        value_84=$(echo "$_RSIQuoteListParam" | cut -f 84 -d ',')
        value_85=$(echo "$_RSIQuoteListParam" | cut -f 85 -d ',')
        value_86=$(echo "$_RSIQuoteListParam" | cut -f 86 -d ',')
        value_87=$(echo "$_RSIQuoteListParam" | cut -f 87 -d ',')
        countLowRSI=0
        oneOfTheLastRSILow=0
        if [ "$value_87" -lt "$_lowRSIValueParam" ]; then
            countLowRSI=$((countLowRSI + 1))
            oneOfTheLastRSILow=1
        fi
        if [ "$value_86" -lt "$_lowRSIValueParam" ]; then
            countLowRSI=$((countLowRSI + 1))
            oneOfTheLastRSILow=1
        fi
        if [ "$value_85" -lt "$_lowRSIValueParam" ]; then
            countLowRSI=$((countLowRSI + 1))
        fi
        if [ "$value_84" -lt "$_lowRSIValueParam" ]; then
            countLowRSI=$((countLowRSI + 1))
        fi
        if [ "$value_83" -lt "$_lowRSIValueParam" ]; then
            countLowRSI=$((countLowRSI + 1))
        fi
        if [ "$value_82" -lt "$_lowRSIValueParam" ]; then
            countLowRSI=$((countLowRSI + 1))
        fi
        if [ "$value_81" -lt "$_lowRSIValueParam" ]; then
            countLowRSI=$((countLowRSI + 1))
        fi
        # At least 3 low values out of 7 and one of the last 3 must be under
        if [ "$countLowRSI" -ge 3 ] && [ "$oneOfTheLastRSILow" = 1 ]; then
            alarmAbbrevValue=$countLowRSI"R+"$alarmAbbrevValue
            reasonPrefix="Buy: Low $countLowRSI last RSI (R)"
            resultStrategieUnderratedXLowRSI="$reasonPrefix: $countLowRSI last quotes under level"
            echo "$resultStrategieUnderratedXLowRSI"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

StrategieUnderratedXLowRSI() { 
    _lowRSIValueParam=$1
    _RSIQuoteListParam=$2 
    _outResultFileParam=$3
    _symbolParam=$4
    _symbolNameParam=$5
    _markerOwnStockParam=$6
    _idNotationParam="$7"
    export resultStrategieUnderratedXLowRSI=""

    if [ "${#_RSIQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        # Liste einmal zerlegen (Feld 81 = Index 80, ..., Feld 87 = Index 86)
        IFS=',' read -r -a _rsiFields <<< "$_RSIQuoteListParam"

        countLowRSI=0
        oneOfTheLastRSILow=0
        for idx in 80 81 82 83 84 85 86; do
            v=${_rsiFields[idx]// /}              # führende Leerzeichen entfernen
            if [ -n "$v" ] && [ "$v" -lt "$_lowRSIValueParam" ]; then
                countLowRSI=$((countLowRSI + 1))
                # die letzten beiden Werte (Feld 86 und 87)
                if [ "$idx" -ge 85 ]; then
                    oneOfTheLastRSILow=1
                fi
            fi
        done

        # At least 3 low values out of 7 and one of the last 3 must be under
        if [ "$countLowRSI" -ge 3 ] && [ "$oneOfTheLastRSILow" = 1 ]; then
            alarmAbbrevValue=$countLowRSI"R+"$alarmAbbrevValue
            reasonPrefix="Buy: Low $countLowRSI last RSI (R)"
            resultStrategieUnderratedXLowRSI="$reasonPrefix: $countLowRSI last quotes under level"
            echo "$resultStrategieUnderratedXLowRSI"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieOverratedHighHorizontalMACD function:
# Strategie: MACD value high approch level. MACD must be in the positiv/upper half
# Input: ${x}
# Output: resultStrategieOverratedHighHorizontalMACD
StrategieOverratedHighHorizontalMACD() {
    _MACDQuoteListParam=$1
    _outResultFileParam=$2
    _symbolParam=$3
    _symbolNameParam=$4
    _markerOwnStockParam=$5
    _idNotationParam="$6"
    export resultStrategieOverratedHighHorizontalMACD="" 
   
    if [ "${#_MACDQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        # Remove leading commas
        _MACDQuoteListParam="${_MACDQuoteListParam:25}"
        _MACDQuoteListParam="${_MACDQuoteListParam//,/}"

        valueMACDLast_2=$(echo "${_MACDQuoteListParam}" | cut -d ' ' -f 73)
        valueMACDLast_1=$(echo "${_MACDQuoteListParam}" | cut -d ' ' -f 74)
        valueMACDLast_0=$(echo "${_MACDQuoteListParam}" | cut -d ' ' -f 75)

        isMACDHorizontalAlarm=false
        # Check if MACD is horizontal?
        # BeforeLast Value
        difference=$(echo "$valueMACDLast_1 $valueMACDLast_2" | awk '{print ($1 - $2)}')
        isNegativ=${difference:0:1}
        # Positiv -> up
        # If first criterium positiv -> first step Alarm!
        if [ ! "$isNegativ" = '-' ] || [ "$difference" = 0 ]; then
            # Last Value
            difference=$(echo "$valueMACDLast_0 $valueMACDLast_1" | awk '{print ($1 - $2)}')
            difference0_2=$(echo "$valueMACDLast_0 $valueMACDLast_2" | awk '{print ($1 - $2)}')
            isMACDGenerellPositiv=${valueMACDLast_1:0:1}
            isDifference0_2Positiv=${difference0_2:0:1}
            # If second criterium negativ -> Alarm!
            if [ "$difference" = 0 ] && [ ! "$isMACDGenerellPositiv" = '-' ] && [ ! "$isDifference0_2Positiv" = '-' ]; then
                isMACDHorizontalAlarm=true
            else
                isMACDHorizontalAlarm=false
            fi
        fi
        # is MACD horizontal?
        if [ "$isMACDHorizontalAlarm" = true ]; then
            alarmAbbrevValue=M-$alarmAbbrevValue
            reasonPrefix="Sell: High MACD (M)"
            resultStrategieOverratedHighHorizontalMACD="$reasonPrefix: last MACD $valueMACDLast_0"
            echo "$resultStrategieOverratedHighHorizontalMACD"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieUnderratedLowHorizontalMACD function:
# Strategie: MACD value low approch level. MACD must be in the negativ/lower half
# Input: ${x}
# Output: resultStrategieUnderratedLowHorizontalMACD
StrategieUnderratedLowHorizontalMACD() {
    _MACDQuoteListParam=$1
    _outResultFileParam=$2
    _symbolParam=$3
    _symbolNameParam=$4
    _markerOwnStockParam=$5
    _idNotationParam="$6"    
    export resultStrategieUnderratedLowHorizontalMACD=""

    if [ "${#_MACDQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        # Remove leading commas
        _MACDQuoteListParam="${_MACDQuoteListParam:25}"
        _MACDQuoteListParam="${_MACDQuoteListParam//,/}"
        #echo "_MACDQuoteListParam=${_MACDQuoteListParam}"  

        valueMACDLast_3=$(echo "${_MACDQuoteListParam}" | cut -d ' ' -f 72)
        valueMACDLast_2=$(echo "${_MACDQuoteListParam}" | cut -d ' ' -f 73) 
        valueMACDLast_1=$(echo "${_MACDQuoteListParam}" | cut -d ' ' -f 74)
        valueMACDLast_0=$(echo "${_MACDQuoteListParam}" | cut -d ' ' -f 75) 

        isMACDHorizontalAlarm1=false
        isMACDHorizontalAlarm2=false

        isNegativMACDLast_0=${valueMACDLast_0:0:1}
        isNegativMACDLast_1=${valueMACDLast_1:0:1}
        isNegativMACDLast_2=${valueMACDLast_2:0:1}
        isNegativMACDLast_3=${valueMACDLast_3:0:1}
        if [ "$isNegativMACDLast_0" = '-' ] && [ "$isNegativMACDLast_1" = '-' ] && [ "$isNegativMACDLast_2" = '-' ] && [ "$isNegativMACDLast_3" = '-' ]; then
            isMACDHorizontalAlarm1=true
        fi

        # Check if MACD is horizontal?
        # BeforeLast Value
        difference=$(echo "$valueMACDLast_1 $valueMACDLast_2" | awk '{print ($1 - $2)}')

        isNegativ=${difference:0:1}
        # Negativ -> down
        # If first criterium negativ -> first step Alarm!
        if [ "$isNegativ" = '-' ] || [ "$difference" = 0 ]; then
            # Last Value
            difference0_1=$(echo "$valueMACDLast_0 $valueMACDLast_1" | awk '{print ($1 - $2)}')
            isDifference0_1Negativ=${difference0_1:0:1}
            # If second criterium positiv -> Alarm!
            if [ "$isDifference0_1Negativ" = '-' ] || [ "$difference0_1" = 0 ]; then
                isMACDHorizontalAlarm2=true
            else
                isMACDHorizontalAlarm2=false
            fi
        fi
        # is MACD horizontal?
        if [ "$isMACDHorizontalAlarm1" = true ] && [ "$isMACDHorizontalAlarm2" = true ]; then
            alarmAbbrevValue=M+$alarmAbbrevValue
            reasonPrefix="Buy: Low MACD (M)"
            resultStrategieUnderratedLowHorizontalMACD="$reasonPrefix: last MACD $valueMACDLast_0"
            echo "$resultStrategieUnderratedLowHorizontalMACD"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieOverratedByPercentAndStochastic function:
# Strategie: High Percent & Stochastic
# Input: ${x}
# Output: resultStrategieOverratedByPercentAndStochastic
StrategieOverratedByPercentAndStochastic() {
    _lastStochasticQuoteRoundedParam=$1
    _stochasticPercentageUpperParam=$2
    _lastOverAgv18Param=$3
    _lastOverAgv38Param=$4
    _lastOverAgv95Param=$5
    _agv18OverAgv38Param=$6
    _agv38OverAgv95Param=$7
    _agv18OverAgv95Param=$8
    _lastPriceParam=$9
    _percentageLesserFactorParam=${10} # 10th and more need {}
    _outResultFileParam=${11} # 10th and more need {}
    _symbolParam=${12} # 10th and more need {}
    _symbolNameParam=${13} # 10th and more need {}
    _markerOwnStockParam=${14} # 10th and more need {}
    _idNotationParam=${15} # 10th and more need {}
    export resultStrategieOverratedByPercentAndStochastic=""

    if [ "${#_lastStochasticQuoteRoundedParam}" -gt 0 ] &&  # Check if value makes sense
       [ "$_lastStochasticQuoteRoundedParam" -gt "$_stochasticPercentageUpperParam" ] && 
       [ "$_lastOverAgv18Param" = 1 ] && [ "$_lastOverAgv38Param" = 1 ] && [ "$_lastOverAgv95Param" = 1 ] && 
       [ "$_agv18OverAgv38Param" = 1 ] && [ "$_agv38OverAgv95Param" = 1 ] && [ "$_agv18OverAgv95Param" = 1 ]; then
        alarmAbbrevValue=P-$alarmAbbrevValue
        reasonPrefix="Sell: High Percent, Stochastic (P)"
        resultStrategieOverratedByPercentAndStochastic="$reasonPrefix: $_lastPriceParam€ is $_percentageLesserFactorParam over Avg18 > Avg38 > Avg95 and Stoch14 $_lastStochasticQuoteRoundedParam over level"
        echo "$resultStrategieOverratedByPercentAndStochastic"
        WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
    fi
}

# StrategieUnderratedByPercentAndStochastic function:
# Strategie: Low Percent & Stochastic
# Input: ${x}
# Output: resultStrategieUnderratedByPercentAndStochastic
StrategieUnderratedByPercentAndStochastic() {
    _lastStochasticQuoteRoundedParam=$1
    _stochasticPercentageLowerParam=$2
    _lastUnderAgv18Param=$3
    _lastUnderAgv38Param=$4
    _lastUnderAgv95Param=$5
    _agv18UnderAgv38Param=$6
    _agv38UnderAgv95Param=$7
    _agv18UnderAgv95Param=$8
    _lastPriceParam=$9
    _percentageGreaterFactorParam=${10} # 10th and more need {}
    _outResultFileParam=${11} # 10th and more need {}
    _symbolParam=${12} # 10th and more need {}
    _symbolNameParam=${13} # 10th and more need {}
    _markerOwnStockParam=${14} # 10th and more need {}
    _idNotationParam=${15} # 10th and more need {}
    export resultStrategieUnderratedByPercentAndStochastic=""

    if [ "${#_lastStochasticQuoteRoundedParam}" -gt 0 ] && # Check if value makes sense
       [ "$_lastStochasticQuoteRoundedParam" -lt "$_stochasticPercentageLowerParam" ] && 
       [ "$_lastUnderAgv18Param" = 1 ] && [ "$_lastUnderAgv38Param" = 1 ] && [ "$_lastUnderAgv95Param" = 1 ] && 
       [ "$_agv18UnderAgv38Param" = 1 ] && [ "$_agv38UnderAgv95Param" = 1 ] && [ "$_agv18UnderAgv95Param" = 1 ]; then
        alarmAbbrevValue=P+$alarmAbbrevValue
        reasonPrefix="Buy: Low Percent, Stochastic (P)"
        resultStrategieUnderratedByPercentAndStochastic="$reasonPrefix: $_lastPriceParam€ is $_percentageGreaterFactorParam under Avg18 &lt; Avg38 &lt; Avg95 and Stoch14 $_lastStochasticQuoteRoundedParam under level"
        resultStrategieUnderratedByPercentAndStochasticEcho="${resultStrategieUnderratedByPercentAndStochastic//&lt;/<}"
        echo "$resultStrategieUnderratedByPercentAndStochasticEcho"
        WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
    fi
}

# StrategieOverratedXHighStochastic function:
# 4 last values over _highStochasticValueParam and one of the last is over?
# Strategie: High Stochastic X last values over highStochasticValue
# Input: ${x}
# Output: resultStrategieOverratedXHighStochastic
StrategieOverratedXHighStochastic() {  
    _highStochasticValueParam=$1
    _stochasticQuoteListParam=$2
    _outResultFileParam=$3
    _symbolParam=$4
    _symbolNameParam=$5
    _markerOwnStockParam=$6
    _idNotationParam="$7"
    export resultStrategieOverratedXHighStochastic=""

    if [ "${#_stochasticQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        # Revers and output the last X numbers. Attention only works for SINGLE digst numbers!
        _stochasticQuoteListParam=$(echo "$_stochasticQuoteListParam" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}' | awk -F',' '{ print $1 "," $2 "," $3 "," $4 "," $5 "," $6 "," $7 "," $8 }' )
        OLDIFS=$IFS
        # Warning do NOT quote this!! "$_stochasticQuoteListParam"
        # shellcheck disable=SC2086
        IFS="," set -- $_stochasticQuoteListParam
        # Cut comma, like: ",22" -> "22"

        value1="${1:1:2}"
        value2="${2:1:2}"
        value3="${3:1:2}"
        value4="${4:1:2}"
        value5="${5:1:2}"
        value6="${6:1:2}"
        value7="${7:1:2}"

        # revsers digits '18' will be '81'
        value1=$(echo "$value1" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}')
        value2=$(echo "$value2" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}')
        value3=$(echo "$value3" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}')
        value4=$(echo "$value4" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}')
        value5=$(echo "$value5" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}')
        value6=$(echo "$value6" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}')
        value7=$(echo "$value7" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}')
        IFS=$OLDIFS

        # Deal with 100
        if [ "$value1" = '00' ]; then
            value1=99
        fi
        if [ "$value2" = '00' ]; then
            value2=99
        fi
        if [ "$value3" = '00' ]; then
            value3=99
        fi
        if [ "$value4" = '00' ]; then
            value4=99
        fi
        if [ "$value5" = '00' ]; then
            value5=99
        fi
        if [ "$value6" = '00' ]; then
            value6=99
        fi
        if [ "$value7" = '00' ]; then
            value7=99
        fi

        howManyOverHighStochasticValue=0
        oneOfTheLastStochasticHigh=0
        if [ "${#value1}" -gt 1 ] && [ "$value1" -gt "$_highStochasticValueParam" ]; then
            howManyOverHighStochasticValue=$((howManyOverHighStochasticValue + 1))
            oneOfTheLastStochasticHigh=1
        fi
        if [ "${#value2}" -gt 1 ] && [ "$value2" -gt "$_highStochasticValueParam" ]; then
            howManyOverHighStochasticValue=$((howManyOverHighStochasticValue + 1))
            oneOfTheLastStochasticHigh=1
        fi
        if [ "${#value3}" -gt 1 ] && [ "$value3" -gt "$_highStochasticValueParam" ]; then
            howManyOverHighStochasticValue=$((howManyOverHighStochasticValue + 1))
        fi
        if [ "${#value4}" -gt 1 ] && [ "$value4" -gt "$_highStochasticValueParam" ]; then
            howManyOverHighStochasticValue=$((howManyOverHighStochasticValue + 1))
        fi
        if [ "${#value5}" -gt 1 ] && [ "$value5" -gt "$_highStochasticValueParam" ]; then
            howManyOverHighStochasticValue=$((howManyOverHighStochasticValue + 1))
        fi
        if [ "${#value6}" -gt 1 ] && [ "$value6" -gt "$_highStochasticValueParam" ]; then
            howManyOverHighStochasticValue=$((howManyOverHighStochasticValue + 1))
        fi
        if [ "${#value7}" -gt 1 ] && [ "$value7" -gt "$_highStochasticValueParam" ]; then
            howManyOverHighStochasticValue=$((howManyOverHighStochasticValue + 1))
        fi

        # 4 last values over _highStochasticValueParam and one of the last is over?
        if [ "$howManyOverHighStochasticValue" -ge 4 ] && [ "$oneOfTheLastStochasticHigh" = 1 ]; then
            alarmAbbrevValue=$howManyOverHighStochasticValue"S-"$alarmAbbrevValue
            reasonPrefix="Sell: High $howManyOverHighStochasticValue last Stochastic (S)"
            resultStrategieOverratedXHighStochastic="$reasonPrefix: $howManyOverHighStochasticValue last quotes over level"
            echo "$resultStrategieOverratedXHighStochastic"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieUnderratedXLowStochastic function:
# 4 last values under _lowStochasticValueParam and one of the last is under?
# Strategie: Low Stochastic X last values under lowStochasticValue
# Input: ${x}
# Output: resultStrategieUnderratedXLowStochastic
StrategieUnderratedXLowStochastic_OLD() {
    _lowStochasticValueParam=$1
    _stochasticQuoteListParam=$2
    _outResultFileParam=$3
    _symbolParam=$4
    _symbolNameParam=$5
    _markerOwnStockParam=$6
    _idNotationParam="$7"
    export resultStrategieUnderratedXLowStochastic=""

    if [ "${#_stochasticQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        # Revers and output the last X numbers. Attention only works for single digst numbers!
        _stochasticQuoteListParam=$(echo "$_stochasticQuoteListParam" | awk '{ for(i = length; i!=0; i--) x = x substr($0, i, 1);} END {print x}' | awk -F',' '{ print $1 "," $2 "," $3 "," $4 "," $5 "," $6 "," $7 "," $8 }' )
        OLDIFS=$IFS
        # Warning do NOT quote this!! "$_stochasticQuoteListParam"
        # shellcheck disable=SC2086
        IFS="," set -- $_stochasticQuoteListParam
        # Cut comma, like: ",22" -> "22"

        value1="${1:1:2}"
        value2="${2:1:2}"
        value3="${3:1:2}"
        value4="${4:1:2}"
        value5="${5:1:2}"
        value6="${6:1:2}"
        value7="${7:1:2}"

        IFS=$OLDIFS
        howManyUnderLowStochasticValue=0
        oneOfTheLastStochasticLow=0
        # Check string length and low stochastic parameter
        if [ ! "${#value1}" -gt 1 ] && [ "$value1" -lt "$_lowStochasticValueParam" ]; then
            howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
            oneOfTheLastStochasticLow=1
        fi
        if [ ! "${#value2}" -gt 1 ] && [ "$value2" -lt "$_lowStochasticValueParam" ]; then
            howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
            oneOfTheLastStochasticLow=1
        fi
        if [ ! "${#value3}" -gt 1 ] && [ "$value3" -lt "$_lowStochasticValueParam" ]; then
            howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
        fi
        if [ ! "${#value4}" -gt 1 ] && [ "$value4" -lt "$_lowStochasticValueParam" ]; then
            howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
        fi
        if [ ! "${#value5}" -gt 1 ] && [ "$value5" -lt "$_lowStochasticValueParam" ]; then
            howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
        fi
        if [ ! "${#value6}" -gt 1 ] && [ "$value6" -lt "$_lowStochasticValueParam" ]; then
            howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
        fi
        if [ ! "${#value7}" -gt 1 ] && [ "$value7" -lt "$_lowStochasticValueParam" ]; then
            howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
        fi

        # 4 last values under _lowStochasticValueParam and one of the last is under?
        if [ "$howManyUnderLowStochasticValue" -ge 4 ] && [ "$oneOfTheLastStochasticLow" = 1 ]; then
            alarmAbbrevValue=$howManyUnderLowStochasticValue"S+"$alarmAbbrevValue
            reasonPrefix="Buy: Low $howManyUnderLowStochasticValue last Stochastic (S)"
            resultStrategieUnderratedXLowStochastic="$reasonPrefix: $howManyUnderLowStochasticValue last quotes under level"
            echo "$resultStrategieUnderratedXLowStochastic"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

StrategieUnderratedXLowStochastic() {
    _lowStochasticValueParam=$1
    _stochasticQuoteListParam=$2
    _outResultFileParam=$3
    _symbolParam=$4
    _symbolNameParam=$5
    _markerOwnStockParam=$6
    _idNotationParam="$7"
    export resultStrategieUnderratedXLowStochastic=""

    if [ "${#_stochasticQuoteListParam}" -gt 1 ]; then # Check if value makes sense
        # Liste einmal zerlegen: " , , 45, 30, 12, 5," -> Array ohne Prozessstart
        IFS=',' read -r -a _stoFields <<< "$_stochasticQuoteListParam"
        _stoCount=${#_stoFields[@]}

        howManyUnderLowStochasticValue=0
        oneOfTheLastStochasticLow=0
        # Die letzten 7 Werte, neuester zuerst (k=0 ist der neueste)
        for ((k = 0; k < 7 && k < _stoCount; k++)); do
            v=${_stoFields[_stoCount - 1 - k]// /}      # Leerzeichen entfernen
            if [ -n "$v" ] && [ "$v" -lt "$_lowStochasticValueParam" ]; then
                howManyUnderLowStochasticValue=$((howManyUnderLowStochasticValue + 1))
                if [ "$k" -lt 2 ]; then                  # einer der letzten beiden
                    oneOfTheLastStochasticLow=1
                fi
            fi
        done

        # 4 last values under _lowStochasticValueParam and one of the last is under?
        if [ "$howManyUnderLowStochasticValue" -ge 4 ] && [ "$oneOfTheLastStochasticLow" = 1 ]; then
            alarmAbbrevValue=$howManyUnderLowStochasticValue"S+"$alarmAbbrevValue
            reasonPrefix="Buy: Low $howManyUnderLowStochasticValue last Stochastic (S)"
            resultStrategieUnderratedXLowStochastic="$reasonPrefix: $howManyUnderLowStochasticValue last quotes under level"
            echo "$resultStrategieUnderratedXLowStochastic"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieOverratedHighStochasticHighRSIHighMACD function:
# Strategie: High Stochastic and High RSI last quote over highRSIValue and + MACD
# Input: ${x}
# Output: resultStrategieOverratedHighStochasticHighRSIHighMACD
StrategieOverratedHighStochasticHighRSIHighMACD() {
    _highStochasticValueParam=$1
    _highRSIQuoteParam=$2
    _lastStochasticQuoteRoundedParam=$3
    _lastRSIQuoteRoundedParam=$4
    _lastMACDValueParam=$5
    _outResultFileParam=$6
    _symbolParam=$7
    _symbolNameParam=$8
    _markerOwnStockParam=$9
    _idNotationParam=${10} # 10th and more need {}
    export resultStrategieOverratedHighStochasticHighRSIHighMACD=""

    if [ "${#_lastStochasticQuoteRoundedParam}" -gt 0 ] && [ "${#_lastRSIQuoteRoundedParam}" -gt 0 ] && [ "${#_lastMACDValueParam}" -gt 0 ]; then # Check if value makes sense
        _lastMACDValueParamSign=${_lastMACDValueParam:0:1}
        # Last Stochastic quote over _highStochasticValueParam and Last RSI quote over _highRSIValue and _lastMACDValueParam is positiv
        if [ "$_lastStochasticQuoteRoundedParam" -gt "$_highStochasticValueParam" ] && [ "$_lastRSIQuoteRoundedParam" -gt "$_highRSIQuoteParam" ] && [ ! "$_lastMACDValueParamSign" = '-' ]; then
            alarmAbbrevValue=C-$alarmAbbrevValue
            reasonPrefix="Sell: High Stochastic, RSI, MACD+ (C)"
            resultStrategieOverratedHighStochasticHighRSIHighMACD="$reasonPrefix: Stochastic $_lastStochasticQuoteRoundedParam over level and RSI $_lastRSIQuoteRoundedParam over level"
            echo "$resultStrategieOverratedHighStochasticHighRSIHighMACD"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$RED" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}

# StrategieUnderratedLowStochasticLowRSILowMACD function:
# Strategie: Low Stochastic and Low RSI last quote under lowRSIValue and - MACD
# Input: ${x}
# Output: resultStrategieLowStochasticUnderratedLowRSI
StrategieUnderratedLowStochasticLowRSILowMACD() {
    _lowStochasticValueParam=$1
    _lowRSIQuoteParam=$2
    _lastStochasticQuoteRoundedParam=$3
    _lastRSIQuoteRoundedParam=$4
    _lastMACDValueParam=$5
    _outResultFileParam=$6
    _symbolParam=$7
    _symbolNameParam=$8
    _markerOwnStockParam=$9
    _idNotationParam=${10} # 10th and more need {}
    export resultStrategieUnderratedLowStochasticLowRSILowMACD=""

    if [ "${#_lastStochasticQuoteRoundedParam}" -gt 0 ] && [ "${#_lastRSIQuoteRoundedParam}" -gt 0 ] && [ "${#_lastMACDValueParam}" -gt 0 ]; then # Check if value makes sense
        _lastMACDValueParamSign=${_lastMACDValueParam:0:1}
        # Last Stochastic quote under _lowStochasticValueParam and Last RSI quote under _lowRSIValue and _lastMACDValueParam is negativ
        if [ "$_lastStochasticQuoteRoundedParam" -lt "$_lowStochasticValueParam" ] && [ "$_lastRSIQuoteRoundedParam" -lt "$_lowRSIQuoteParam" ] && [ "$_lastMACDValueParamSign" = '-' ]; then
            alarmAbbrevValue=C+$alarmAbbrevValue
            reasonPrefix="Buy: Low Stochastic, RSI, MACD- (C)"
            resultStrategieUnderratedLowStochasticLowRSILowMACD="$reasonPrefix: Stochastic $_lastStochasticQuoteRoundedParam under level and RSI $_lastRSIQuoteRoundedParam under level"
            echo "$resultStrategieUnderratedLowStochasticLowRSILowMACD"
            WriteComdirectUrlAndStoreFileList "$_outResultFileParam" "$_symbolParam" "$_symbolNameParam" "$GREEN" "$_markerOwnStockParam" "$reasonPrefix" "$lowMarketCapLinkBackgroundColor" "" "$_idNotationParam"
        fi
    fi
}
