#!/bin/bash

# Misst 1000 Aufrufe von bc (und zum Vergleich awk)
# Call: . performance-test.sh
percentageParam=5
runs=1000

echo "performance-test ..."

# --- bc ---
START_TIME_MEASUREMENT=$(date +%s);
for ((i = 0; i < runs; i++)); do
  percentageLesserFactor=$(echo "scale=2;(100+$percentageParam)/100" | bc)
done
END_TIME_MEASUREMENT=$(date +%s);
echo "bc Ergenis: $percentageLesserFactor"
echo $((END_TIME_MEASUREMENT-START_TIME_MEASUREMENT)) | awk '{print int($1/60)":"int($1%60)}'
echo "time elapsed."

# --- awk ---
START_TIME_MEASUREMENT=$(date +%s);
for ((i = 0; i < runs; i++)); do
  percentageLesserFactor=$(awk -v p="$percentageParam" 'BEGIN { printf "%.2f", (100 + p) / 100 }')
done
END_TIME_MEASUREMENT=$(date +%s);
echo "awk Ergenis: $percentageLesserFactor"
echo $((END_TIME_MEASUREMENT-START_TIME_MEASUREMENT)) | awk '{print int($1/60)":"int($1%60)}'
echo "time elapsed."
