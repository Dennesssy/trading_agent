#!/bin/bash
# Continuous AUD/USD rate monitor with alerts
# Requires: curl, jq, terminal-notifier (optional)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Configuration
INTERVAL=${1:-60}  # Check interval in seconds (default: 60)
ALERT_THRESHOLD=${2:-10}  # Alert on moves > X pips (default: 10)
DATA_DIR="${HOME}/Development/trading_agent/data"
LOG_FILE="$DATA_DIR/rate_history.log"

mkdir -p "$DATA_DIR"

# Initialize
PREV_RATE=""
SESSION_START=$(date +%s)
CHECK_COUNT=0
TOTAL_PIPS=0

# Function to get current trading session
get_session() {
    HOUR=$(date -u +"%H")
    case $HOUR in
        22|23|0[0-6]) echo "Sydney" ;;
        0[0-8]) echo "Tokyo" ;;
        0[8-9]|1[0-6]) echo "London" ;;
        1[3-9]|2[0-1]) echo "New York" ;;
        *) echo "Overlap" ;;
    esac
}

# Function to send notification (macOS)
send_alert() {
    local MESSAGE=$1
    local TITLE=$2

    # Try terminal-notifier first, fall back to osascript
    if command -v terminal-notifier &> /dev/null; then
        terminal-notifier -title "$TITLE" -message "$MESSAGE" -sound default 2>/dev/null
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        osascript -e "display notification \"$MESSAGE\" with title \"$TITLE\"" 2>/dev/null
    fi
}

# Function to fetch rate
fetch_rate() {
    curl -s --max-time 5 "https://api.frankfurter.app/latest?from=AUD&to=USD" 2>/dev/null | jq -r '.rates.USD // empty'
}

# Header
clear
echo -e "${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║          AUD/USD RATE MONITOR - LIVE                        ║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║  Interval: ${INTERVAL}s  │  Alert: >${ALERT_THRESHOLD} pips  │  Ctrl+C to stop       ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Main loop
while true; do
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
    UTC_TIME=$(date -u +"%H:%M")
    SESSION=$(get_session)

    # Fetch rate
    RATE=$(fetch_rate)

    if [ -n "$RATE" ] && [ "$RATE" != "null" ]; then
        ((CHECK_COUNT++))

        # Calculate change if we have previous rate
        if [ -n "$PREV_RATE" ]; then
            CHANGE=$(echo "scale=6; $RATE - $PREV_RATE" | bc)
            PIPS=$(echo "scale=1; $CHANGE * 10000" | bc)
            ABS_PIPS=$(echo "$PIPS" | tr -d '-')

            # Determine direction and color
            if (( $(echo "$CHANGE > 0" | bc -l) )); then
                ARROW="▲"
                COLOR=$GREEN
            elif (( $(echo "$CHANGE < 0" | bc -l) )); then
                ARROW="▼"
                COLOR=$RED
            else
                ARROW="─"
                COLOR=$YELLOW
            fi

            # Track total movement
            TOTAL_PIPS=$(echo "scale=1; $TOTAL_PIPS + $ABS_PIPS" | bc)

            # Alert on significant moves
            if (( $(echo "$ABS_PIPS >= $ALERT_THRESHOLD" | bc -l) )); then
                echo -e "${BOLD}${COLOR}  ⚠️  ALERT: ${ABS_PIPS} pip move!${NC}"
                send_alert "AUD/USD moved ${ABS_PIPS} pips to ${RATE}" "Forex Alert"
            fi

            # Output line
            printf "${BLUE}[%s]${NC} %s ${BOLD}%s${NC} ${COLOR}%s %+.1f pips${NC} ${YELLOW}[%s]${NC}\n" \
                "$TIMESTAMP" "AUD/USD:" "$RATE" "$ARROW" "$PIPS" "$SESSION"

        else
            # First reading
            echo -e "${BLUE}[$TIMESTAMP]${NC} AUD/USD: ${BOLD}$RATE${NC} ${YELLOW}[Initial reading]${NC}"
        fi

        # Log to file
        echo "$TIMESTAMP,$RATE,$PIPS,$SESSION" >> "$LOG_FILE"

        # Update previous rate
        PREV_RATE=$RATE

    else
        echo -e "${RED}[$TIMESTAMP] Failed to fetch rate${NC}"
    fi

    # Sleep until next check
    sleep $INTERVAL
done

# Cleanup (on Ctrl+C)
trap cleanup EXIT
cleanup() {
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${NC}"
    echo -e "${CYAN}  SESSION SUMMARY${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════${NC}"
    DURATION=$(($(date +%s) - SESSION_START))
    MINUTES=$((DURATION / 60))
    echo -e "  Duration: ${MINUTES} minutes"
    echo -e "  Checks: $CHECK_COUNT"
    echo -e "  Total movement: ${TOTAL_PIPS} pips"
    echo -e "${CYAN}═══════════════════════════════════════════${NC}"
}
