#!/bin/bash

# File storing the timestamp of the last successful claim
LAST_CLAIM_FILE="/root/last_claim_time.txt"

# Claim interval: 5 days = 432000 seconds
CLAIM_INTERVAL=$((5 * 24 * 3600))

auto_claim() {
    printf 'y\n' | netrum-claim
    date +%s > "$LAST_CLAIM_FILE"  # Update last claim timestamp
}

netrum-mining-log | while read -r line; do
    # Process only lines containing "Mined" or "Speed"
    if [[ "$line" != *"Mined"* ]] && [[ "$line" != *"Speed"* ]]; then
        continue
    fi

    # Extract progress percentage
    PCT=$(echo "$line" | awk -F'|' '{print $2}' | tr -dc '0-9.')

    # Extract status text
    STATUS=$(echo "$line" | awk -F'|' '{print $5}' | sed 's/Status://I' | xargs)

    # Current timestamp
    NOW=$(date +%s)

    # Last claim timestamp
    if [[ -f "$LAST_CLAIM_FILE" ]]; then
        LAST_CLAIM=$(cat "$LAST_CLAIM_FILE")
    else
        LAST_CLAIM=0
    fi

    # Conditions:
    # 1. At least 5 days passed since last claim
    # 2. Progress >= 100% OR status contains "claim pending"
    if (( NOW - LAST_CLAIM >= CLAIM_INTERVAL )) && \
       { (( $(echo "$PCT >= 100" | bc -l) )) || [[ "${STATUS,,}" == *"claim pending"* ]]; }; then
        echo "$(date '+%F %T') Progress: ${PCT}% - Status: $STATUS -> Auto-claim triggered."
        auto_claim
    fi
done
