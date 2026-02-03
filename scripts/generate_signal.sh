#!/bin/bash
# Generate AUD/USD trading signal
# Combines rate data, commodities, and calendar into a signal

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

DATA_DIR="${HOME}/Development/trading_agent/data"
SCRIPTS_DIR="${HOME}/Development/trading_agent/scripts"
LOGS_DIR="${HOME}/Development/trading_agent/logs"

mkdir -p "$DATA_DIR" "$LOGS_DIR"

# Get current trading session
get_session() {
    HOUR=$(date -u +"%H")
    case $HOUR in
        22|23) echo "Sydney (Early)" ;;
        0[0-6]) echo "Sydney/Tokyo Overlap" ;;
        0[7-8]) echo "Tokyo" ;;
        0[8-9]|1[0-2]) echo "London (Early)" ;;
        1[3-6]) echo "London/New York Overlap" ;;
        1[7-9]|2[0-1]) echo "New York" ;;
        *) echo "Low Liquidity" ;;
    esac
}

get_session_volatility() {
    HOUR=$(date -u +"%H")
    case $HOUR in
        1[3-6]) echo "HIGH" ;;  # London/NY overlap
        0[8-9]|1[0-2]) echo "HIGH" ;;  # London
        1[7-9]|2[0-1]) echo "MEDIUM" ;;  # NY
        0[0-6]) echo "MEDIUM" ;;  # Tokyo
        *) echo "LOW" ;;
    esac
}

echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║           AUD/USD TRADING SIGNAL GENERATOR                      ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Step 1: Fetch current rate
echo -e "${BLUE}[1/4] Fetching current rate...${NC}"
RATE_RESULT=$(curl -s --max-time 5 "https://api.frankfurter.app/latest?from=AUD&to=USD" 2>/dev/null)
CURRENT_RATE=$(echo "$RATE_RESULT" | jq -r '.rates.USD // empty')

if [ -z "$CURRENT_RATE" ]; then
    echo -e "${RED}Failed to fetch rate. Cannot generate signal.${NC}"
    exit 1
fi

echo -e "  Current Rate: ${GREEN}${BOLD}$CURRENT_RATE${NC}"
echo ""

# Step 2: Get commodities
echo -e "${BLUE}[2/4] Checking commodities...${NC}"
GOLD_RESULT=$(curl -s --max-time 5 "https://api.metals.live/v1/spot/gold" 2>/dev/null)
GOLD_PRICE=$(echo "$GOLD_RESULT" | jq -r '.[0].price // empty' 2>/dev/null)

if [ -n "$GOLD_PRICE" ]; then
    echo -e "  Gold: ${GREEN}\$${GOLD_PRICE}${NC}/oz"
    COMMODITY_SCORE=5  # Slight positive if gold data available
else
    echo -e "  Gold: ${YELLOW}unavailable${NC}"
    COMMODITY_SCORE=0
fi
echo ""

# Step 3: Check for high-impact events
echo -e "${BLUE}[3/4] Checking economic calendar...${NC}"
CALENDAR=$(curl -s --max-time 5 "https://nfs.faireconomy.media/ff_calendar_thisweek.json" 2>/dev/null)
TODAY=$(date +"%Y-%m-%d")

if [ -n "$CALENDAR" ]; then
    # Check for today's high impact events
    HIGH_TODAY=$(echo "$CALENDAR" | jq "[.[] | select((.country == \"AUD\" or .country == \"USD\") and .impact == \"High\" and .date == \"$TODAY\")] | length")

    if [ "$HIGH_TODAY" -gt 0 ]; then
        echo -e "  ${RED}⚠️  $HIGH_TODAY high-impact event(s) today!${NC}"
        EVENT_WARNING=true
        EVENT_PENALTY=-20
    else
        echo -e "  ${GREEN}No high-impact events today${NC}"
        EVENT_WARNING=false
        EVENT_PENALTY=0
    fi
else
    echo -e "  ${YELLOW}Calendar unavailable${NC}"
    EVENT_WARNING=false
    EVENT_PENALTY=-5  # Small penalty for uncertainty
fi
echo ""

# Step 4: Generate signal
echo -e "${BLUE}[4/4] Generating signal...${NC}"
echo ""

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
SESSION=$(get_session)
VOLATILITY=$(get_session_volatility)

# Simple scoring based on available data
# In production, this would use technical indicators
BASE_SCORE=50  # Neutral starting point
COMMODITY_IMPACT=$COMMODITY_SCORE
EVENT_IMPACT=$EVENT_PENALTY

# Session bonus/penalty
case $VOLATILITY in
    "HIGH") SESSION_SCORE=10 ;;
    "MEDIUM") SESSION_SCORE=5 ;;
    "LOW") SESSION_SCORE=-5 ;;
esac

TOTAL_SCORE=$((BASE_SCORE + COMMODITY_IMPACT + EVENT_IMPACT + SESSION_SCORE))

# Determine signal
if [ $TOTAL_SCORE -ge 65 ]; then
    SIGNAL="BUY"
    SIGNAL_COLOR=$GREEN
    CONFIDENCE="HIGH"
elif [ $TOTAL_SCORE -ge 55 ]; then
    SIGNAL="BUY"
    SIGNAL_COLOR=$GREEN
    CONFIDENCE="MEDIUM"
elif [ $TOTAL_SCORE -ge 45 ]; then
    SIGNAL="HOLD"
    SIGNAL_COLOR=$YELLOW
    CONFIDENCE="LOW"
elif [ $TOTAL_SCORE -ge 35 ]; then
    SIGNAL="SELL"
    SIGNAL_COLOR=$RED
    CONFIDENCE="MEDIUM"
else
    SIGNAL="SELL"
    SIGNAL_COLOR=$RED
    CONFIDENCE="HIGH"
fi

# Calculate levels (simplified - in production use ATR)
if [ "$SIGNAL" == "BUY" ]; then
    ENTRY=$(echo "scale=4; $CURRENT_RATE" | bc)
    STOP=$(echo "scale=4; $CURRENT_RATE - 0.0050" | bc)
    TP1=$(echo "scale=4; $CURRENT_RATE + 0.0050" | bc)
    TP2=$(echo "scale=4; $CURRENT_RATE + 0.0100" | bc)
    TP3=$(echo "scale=4; $CURRENT_RATE + 0.0150" | bc)
elif [ "$SIGNAL" == "SELL" ]; then
    ENTRY=$(echo "scale=4; $CURRENT_RATE" | bc)
    STOP=$(echo "scale=4; $CURRENT_RATE + 0.0050" | bc)
    TP1=$(echo "scale=4; $CURRENT_RATE - 0.0050" | bc)
    TP2=$(echo "scale=4; $CURRENT_RATE - 0.0100" | bc)
    TP3=$(echo "scale=4; $CURRENT_RATE - 0.0150" | bc)
else
    ENTRY=$CURRENT_RATE
    STOP="-"
    TP1="-"
    TP2="-"
    TP3="-"
fi

# Output signal
echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║                   AUD/USD TRADING SIGNAL                        ║${NC}"
echo -e "${CYAN}║                   Generated: $(date +"%Y-%m-%d %H:%M") UTC                    ║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC} ▶ SIGNAL: ${SIGNAL_COLOR}${BOLD}$SIGNAL${NC}                                                    ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} ▶ CONFIDENCE: ${BOLD}$CONFIDENCE${NC} (Score: $TOTAL_SCORE/100)                            ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} ▶ SESSION: $SESSION                             ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} ▶ VOLATILITY: $VOLATILITY                                              ${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC}                        TRADE SETUP                               ${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC} CURRENT RATE:    ${BOLD}$CURRENT_RATE${NC}                                       ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} ENTRY:           ${BOLD}$ENTRY${NC}                                           ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} STOP LOSS:       ${RED}$STOP${NC} (50 pips)                                ${CYAN}║${NC}"
echo -e "${CYAN}║${NC}                                                                  ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} TAKE PROFIT 1:   ${GREEN}$TP1${NC} (+50 pips)  R:R 1:1                     ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} TAKE PROFIT 2:   ${GREEN}$TP2${NC} (+100 pips) R:R 1:2                     ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} TAKE PROFIT 3:   ${GREEN}$TP3${NC} (+150 pips) R:R 1:3                     ${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC}                    SCORE BREAKDOWN                               ${CYAN}║${NC}"
echo -e "${CYAN}╠══════════════════════════════════════════════════════════════════╣${NC}"
echo -e "${CYAN}║${NC} Base Score:       $BASE_SCORE                                             ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} Commodity Impact: $COMMODITY_IMPACT                                              ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} Event Impact:     $EVENT_IMPACT                                             ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} Session Bonus:    $SESSION_SCORE                                             ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} ─────────────────────────────────────                           ${CYAN}║${NC}"
echo -e "${CYAN}║${NC} TOTAL:            ${BOLD}$TOTAL_SCORE${NC}                                            ${CYAN}║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${NC}"

if [ "$EVENT_WARNING" = true ]; then
    echo ""
    echo -e "${RED}╔══════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║  ⚠️  WARNING: High-impact event(s) today. Reduce position 50%   ║${NC}"
    echo -e "${RED}╚══════════════════════════════════════════════════════════════════╝${NC}"
fi

echo ""
echo -e "${DIM}Note: This is a simplified signal. For production use, integrate${NC}"
echo -e "${DIM}technical indicators (RSI, MACD, MA), proper S/R levels, and ATR.${NC}"

# Log signal
LOG_FILE="$LOGS_DIR/signals_$(date +%Y%m%d).json"
cat >> "$LOG_FILE" << EOF
{"timestamp":"$TIMESTAMP","signal":"$SIGNAL","confidence":"$CONFIDENCE","score":$TOTAL_SCORE,"rate":$CURRENT_RATE,"session":"$SESSION"}
EOF

echo ""
echo -e "Signal logged to: ${BLUE}$LOG_FILE${NC}"
