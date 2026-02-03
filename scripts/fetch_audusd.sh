#!/bin/bash
# Fetch live AUD/USD rate from multiple sources
# Requires: curl, jq

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Data directory
DATA_DIR="${HOME}/Development/trading_agent/data"
mkdir -p "$DATA_DIR"

echo -e "${BLUE}═══════════════════════════════════════════${NC}"
echo -e "${BLUE}       AUD/USD LIVE RATE FETCHER           ${NC}"
echo -e "${BLUE}═══════════════════════════════════════════${NC}"

# Timestamp
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo -e "Timestamp: ${YELLOW}$TIMESTAMP${NC}"
echo ""

# Source 1: Frankfurter API (ECB rates)
echo -e "${BLUE}[1] Frankfurter API (ECB):${NC}"
FRANK_RESULT=$(curl -s --max-time 5 "https://api.frankfurter.app/latest?from=AUD&to=USD" 2>/dev/null)
if [ $? -eq 0 ] && [ -n "$FRANK_RESULT" ]; then
    FRANK_RATE=$(echo "$FRANK_RESULT" | jq -r '.rates.USD // empty')
    FRANK_DATE=$(echo "$FRANK_RESULT" | jq -r '.date // empty')
    if [ -n "$FRANK_RATE" ]; then
        echo -e "  Rate: ${GREEN}$FRANK_RATE${NC}"
        echo -e "  Date: $FRANK_DATE"
    else
        echo -e "  ${RED}Failed to parse response${NC}"
    fi
else
    echo -e "  ${RED}Request failed${NC}"
    FRANK_RATE=""
fi
echo ""

# Source 2: ExchangeRate-API
echo -e "${BLUE}[2] ExchangeRate-API:${NC}"
ER_RESULT=$(curl -s --max-time 5 "https://open.er-api.com/v6/latest/AUD" 2>/dev/null)
if [ $? -eq 0 ] && [ -n "$ER_RESULT" ]; then
    ER_RATE=$(echo "$ER_RESULT" | jq -r '.rates.USD // empty')
    ER_TIME=$(echo "$ER_RESULT" | jq -r '.time_last_update_utc // empty')
    if [ -n "$ER_RATE" ]; then
        echo -e "  Rate: ${GREEN}$ER_RATE${NC}"
        echo -e "  Updated: $ER_TIME"
    else
        echo -e "  ${RED}Failed to parse response${NC}"
    fi
else
    echo -e "  ${RED}Request failed${NC}"
    ER_RATE=""
fi
echo ""

# Calculate average if both sources available
if [ -n "$FRANK_RATE" ] && [ -n "$ER_RATE" ]; then
    AVG_RATE=$(echo "scale=6; ($FRANK_RATE + $ER_RATE) / 2" | bc)
    echo -e "${GREEN}═══════════════════════════════════════════${NC}"
    echo -e "${GREEN}  AVERAGE RATE: $AVG_RATE${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════${NC}"

    # Calculate pip difference between sources
    DIFF=$(echo "scale=6; ($FRANK_RATE - $ER_RATE)" | bc)
    PIPS=$(echo "scale=1; $DIFF * 10000" | bc)
    echo -e "  Source difference: ${YELLOW}$PIPS pips${NC}"
elif [ -n "$FRANK_RATE" ]; then
    AVG_RATE=$FRANK_RATE
    echo -e "${YELLOW}  Using Frankfurter rate only${NC}"
elif [ -n "$ER_RATE" ]; then
    AVG_RATE=$ER_RATE
    echo -e "${YELLOW}  Using ExchangeRate-API only${NC}"
else
    echo -e "${RED}  No data available from any source${NC}"
    exit 1
fi

echo ""

# Save to file
OUTPUT_FILE="$DATA_DIR/latest_rate.json"
cat > "$OUTPUT_FILE" << EOF
{
  "timestamp": "$TIMESTAMP",
  "currency_pair": "AUD/USD",
  "rates": {
    "frankfurter": ${FRANK_RATE:-null},
    "exchangerate_api": ${ER_RATE:-null},
    "average": $AVG_RATE
  },
  "data_quality": "$([ -n "$FRANK_RATE" ] && [ -n "$ER_RATE" ] && echo "good" || echo "partial")"
}
EOF

echo -e "Data saved to: ${BLUE}$OUTPUT_FILE${NC}"
echo ""

# Check for previous rate and calculate change
PREV_FILE="$DATA_DIR/previous_rate.json"
if [ -f "$PREV_FILE" ]; then
    PREV_RATE=$(jq -r '.rates.average' "$PREV_FILE")
    if [ -n "$PREV_RATE" ] && [ "$PREV_RATE" != "null" ]; then
        CHANGE=$(echo "scale=6; $AVG_RATE - $PREV_RATE" | bc)
        CHANGE_PIPS=$(echo "scale=1; $CHANGE * 10000" | bc)

        if (( $(echo "$CHANGE > 0" | bc -l) )); then
            DIRECTION="▲"
            COLOR=$GREEN
        elif (( $(echo "$CHANGE < 0" | bc -l) )); then
            DIRECTION="▼"
            COLOR=$RED
        else
            DIRECTION="─"
            COLOR=$YELLOW
        fi

        echo -e "Change from last check: ${COLOR}${DIRECTION} ${CHANGE_PIPS} pips${NC}"
    fi
fi

# Save current as previous for next comparison
cp "$OUTPUT_FILE" "$PREV_FILE"

echo ""
echo -e "${BLUE}═══════════════════════════════════════════${NC}"
