#!/bin/bash
# Fetch commodity prices affecting AUD
# Requires: curl, jq

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

DATA_DIR="${HOME}/Development/trading_agent/data"
mkdir -p "$DATA_DIR"

echo -e "${CYAN}═══════════════════════════════════════════${NC}"
echo -e "${CYAN}       COMMODITY PRICE FETCHER             ${NC}"
echo -e "${CYAN}═══════════════════════════════════════════${NC}"

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo -e "Timestamp: ${YELLOW}$TIMESTAMP${NC}"
echo ""

# Gold price from metals.live (free, no API key)
echo -e "${BLUE}[1] GOLD (XAU/USD):${NC}"
GOLD_RESULT=$(curl -s --max-time 10 "https://api.metals.live/v1/spot/gold" 2>/dev/null)
if [ $? -eq 0 ] && [ -n "$GOLD_RESULT" ]; then
    GOLD_PRICE=$(echo "$GOLD_RESULT" | jq -r '.[0].price // empty' 2>/dev/null)
    if [ -n "$GOLD_PRICE" ]; then
        echo -e "  Price: ${GREEN}\$${GOLD_PRICE}${NC} per oz"
    else
        echo -e "  ${YELLOW}Unable to parse gold price${NC}"
        GOLD_PRICE="null"
    fi
else
    echo -e "  ${RED}Request failed${NC}"
    GOLD_PRICE="null"
fi
echo ""

# Silver price
echo -e "${BLUE}[2] SILVER (XAG/USD):${NC}"
SILVER_RESULT=$(curl -s --max-time 10 "https://api.metals.live/v1/spot/silver" 2>/dev/null)
if [ $? -eq 0 ] && [ -n "$SILVER_RESULT" ]; then
    SILVER_PRICE=$(echo "$SILVER_RESULT" | jq -r '.[0].price // empty' 2>/dev/null)
    if [ -n "$SILVER_PRICE" ]; then
        echo -e "  Price: ${GREEN}\$${SILVER_PRICE}${NC} per oz"
    else
        echo -e "  ${YELLOW}Unable to parse silver price${NC}"
        SILVER_PRICE="null"
    fi
else
    echo -e "  ${RED}Request failed${NC}"
    SILVER_PRICE="null"
fi
echo ""

# Note about Iron Ore
echo -e "${BLUE}[3] IRON ORE:${NC}"
echo -e "  ${YELLOW}Note: Iron ore prices require premium API access${NC}"
echo -e "  ${YELLOW}Check: Trading Economics, Platts, or Metal Bulletin${NC}"
echo -e "  ${YELLOW}Current estimate: ~\$110-130/tonne (CFR China)${NC}"
IRON_ORE_PRICE="null"
echo ""

# Note about Copper
echo -e "${BLUE}[4] COPPER:${NC}"
echo -e "  ${YELLOW}Note: LME copper requires premium API access${NC}"
echo -e "  ${YELLOW}Check: LME, Kitco, or Trading Economics${NC}"
COPPER_PRICE="null"
echo ""

# AUD correlation info
echo -e "${CYAN}═══════════════════════════════════════════${NC}"
echo -e "${CYAN}  AUD CORRELATION GUIDE:${NC}"
echo -e "${CYAN}═══════════════════════════════════════════${NC}"
echo -e "  • Gold ↑   = AUD ↑ (moderate correlation)"
echo -e "  • Iron Ore ↑ = AUD ↑ (strong correlation)"
echo -e "  • Copper ↑  = AUD ↑ (risk sentiment)"
echo ""

# Save to file
OUTPUT_FILE="$DATA_DIR/commodities.json"
cat > "$OUTPUT_FILE" << EOF
{
  "timestamp": "$TIMESTAMP",
  "commodities": {
    "gold": {
      "price_usd": ${GOLD_PRICE},
      "unit": "per_oz",
      "source": "metals.live"
    },
    "silver": {
      "price_usd": ${SILVER_PRICE},
      "unit": "per_oz",
      "source": "metals.live"
    },
    "iron_ore": {
      "price_usd": ${IRON_ORE_PRICE},
      "unit": "per_tonne",
      "source": "unavailable",
      "note": "Requires premium API (Trading Economics, Platts)"
    },
    "copper": {
      "price_usd": ${COPPER_PRICE},
      "unit": "per_lb",
      "source": "unavailable",
      "note": "Requires premium API (LME, Kitco)"
    }
  },
  "aud_impact": {
    "gold": "positive_moderate",
    "iron_ore": "positive_strong",
    "copper": "positive_moderate"
  }
}
EOF

echo -e "Data saved to: ${BLUE}$OUTPUT_FILE${NC}"
echo ""
echo -e "${CYAN}═══════════════════════════════════════════${NC}"
