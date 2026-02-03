#!/bin/bash
# Fetch economic calendar for AU and US events
# Requires: curl, jq

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m'

DATA_DIR="${HOME}/Development/trading_agent/data"
mkdir -p "$DATA_DIR"

echo -e "${MAGENTA}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${MAGENTA}║          ECONOMIC CALENDAR - AU & US EVENTS                 ║${NC}"
echo -e "${MAGENTA}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
TODAY=$(date +"%Y-%m-%d")
echo -e "Generated: ${YELLOW}$TIMESTAMP${NC}"
echo ""

# Try Forex Factory calendar API (free)
echo -e "${BLUE}Fetching this week's calendar...${NC}"
echo ""

CALENDAR=$(curl -s --max-time 10 "https://nfs.faireconomy.media/ff_calendar_thisweek.json" 2>/dev/null)

if [ $? -eq 0 ] && [ -n "$CALENDAR" ]; then

    # Filter for AUD and USD events
    AU_EVENTS=$(echo "$CALENDAR" | jq '[.[] | select(.country == "AUD")]')
    US_EVENTS=$(echo "$CALENDAR" | jq '[.[] | select(.country == "USD")]')

    AU_COUNT=$(echo "$AU_EVENTS" | jq 'length')
    US_COUNT=$(echo "$US_EVENTS" | jq 'length')

    # Australian Events
    echo -e "${GREEN}═══════════════════════════════════════════${NC}"
    echo -e "${GREEN}  🇦🇺 AUSTRALIAN EVENTS ($AU_COUNT)${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════${NC}"

    if [ "$AU_COUNT" -gt 0 ]; then
        echo "$AU_EVENTS" | jq -r '.[] | "\(.date) \(.time) | \(.impact) | \(.title) | Forecast: \(.forecast) | Previous: \(.previous)"' | \
        while read -r line; do
            if [[ "$line" == *"High"* ]]; then
                echo -e "${RED}  ⚠️  $line${NC}"
            elif [[ "$line" == *"Medium"* ]]; then
                echo -e "${YELLOW}  ◆  $line${NC}"
            else
                echo -e "  ○  $line"
            fi
        done
    else
        echo -e "  ${YELLOW}No Australian events this week${NC}"
    fi
    echo ""

    # US Events
    echo -e "${BLUE}═══════════════════════════════════════════${NC}"
    echo -e "${BLUE}  🇺🇸 US EVENTS ($US_COUNT)${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════${NC}"

    if [ "$US_COUNT" -gt 0 ]; then
        echo "$US_EVENTS" | jq -r '.[] | "\(.date) \(.time) | \(.impact) | \(.title) | Forecast: \(.forecast) | Previous: \(.previous)"' | \
        while read -r line; do
            if [[ "$line" == *"High"* ]]; then
                echo -e "${RED}  ⚠️  $line${NC}"
            elif [[ "$line" == *"Medium"* ]]; then
                echo -e "${YELLOW}  ◆  $line${NC}"
            else
                echo -e "  ○  $line"
            fi
        done
    else
        echo -e "  ${YELLOW}No US events this week${NC}"
    fi
    echo ""

    # High impact events warning
    echo -e "${RED}═══════════════════════════════════════════${NC}"
    echo -e "${RED}  ⚠️  HIGH IMPACT EVENTS WARNING${NC}"
    echo -e "${RED}═══════════════════════════════════════════${NC}"

    HIGH_IMPACT=$(echo "$CALENDAR" | jq '[.[] | select((.country == "AUD" or .country == "USD") and .impact == "High")]')
    HIGH_COUNT=$(echo "$HIGH_IMPACT" | jq 'length')

    if [ "$HIGH_COUNT" -gt 0 ]; then
        echo -e "${YELLOW}  Reduce position size 50% before these events:${NC}"
        echo "$HIGH_IMPACT" | jq -r '.[] | "  • \(.date) \(.time) - \(.country) \(.title)"' | head -10
        echo ""
        echo -e "${YELLOW}  Trading Rule: No entries 15 min before, 30 min after${NC}"
    else
        echo -e "  ${GREEN}No high impact events this week - normal trading${NC}"
    fi

    # Save to file
    OUTPUT_FILE="$DATA_DIR/economic_calendar.json"
    cat > "$OUTPUT_FILE" << EOF
{
  "timestamp": "$TIMESTAMP",
  "week_of": "$TODAY",
  "australian_events": $AU_EVENTS,
  "us_events": $US_EVENTS,
  "high_impact_count": $HIGH_COUNT
}
EOF

    echo ""
    echo -e "Calendar saved to: ${BLUE}$OUTPUT_FILE${NC}"

else
    echo -e "${RED}Failed to fetch calendar data${NC}"
    echo ""
    echo -e "${YELLOW}Alternative sources:${NC}"
    echo -e "  • https://www.forexfactory.com/calendar"
    echo -e "  • https://www.investing.com/economic-calendar/"
    echo -e "  • https://tradingeconomics.com/calendar"
fi

echo ""
echo -e "${MAGENTA}═══════════════════════════════════════════${NC}"
