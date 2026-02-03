# Live Data Fetcher Agent

## Purpose
Fetch real-time forex rates, commodity prices, and economic data using available CLI tools (curl, httpie, jq).

## Available Tools
- `curl` - HTTP requests
- `httpie` - User-friendly HTTP client
- `jq` - JSON parsing
- `wget` - Alternative fetcher

## Data Endpoints

### 1. AUD/USD Exchange Rate

#### Frankfurter API (Free, ECB Data)
```bash
# Latest rate
curl -s "https://api.frankfurter.app/latest?from=AUD&to=USD" | jq '.rates.USD'

# Historical (for trend)
curl -s "https://api.frankfurter.app/2026-01-01..2026-02-02?from=AUD&to=USD" | jq '.rates'
```

#### ExchangeRate-API (Free, Real-time)
```bash
curl -s "https://open.er-api.com/v6/latest/AUD" | jq '.rates.USD'
```

#### HTTPie alternative
```bash
http GET "https://api.frankfurter.app/latest" from==AUD to==USD
```

### 2. Gold Price (Correlates with AUD)
```bash
# Metal prices API
curl -s "https://api.metals.live/v1/spot/gold" | jq '.[0].price'

# Alternative: goldapi.io (requires key)
curl -s "https://www.goldapi.io/api/XAU/USD" \
  -H "x-access-token: YOUR_KEY" | jq '.price'
```

### 3. Commodity Data (Iron Ore)
Iron ore significantly impacts AUD. Use web scraping or APIs:
```bash
# Business Insider widget (parse HTML)
# Trading Economics (requires scraping)
# Better: Use a financial data provider with API
```

### 4. Economic Calendar
```bash
# Fetch from investing.com or trading economics
# Parse key events for AU and US

# Example: Get calendar from free API
curl -s "https://nfs.faireconomy.media/ff_calendar_thisweek.json" | \
  jq '[.[] | select(.country == "AUD" or .country == "USD")]'
```

## Data Fetch Scripts

### Quick Rate Check
```bash
#!/bin/bash
# scripts/quick_rate.sh
RATE=$(curl -s "https://api.frankfurter.app/latest?from=AUD&to=USD" | jq -r '.rates.USD')
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
echo "{\"timestamp\": \"$TIMESTAMP\", \"rate\": $RATE}"
```

### Rate Monitor with Delta
```bash
#!/bin/bash
# scripts/monitor_delta.sh
PREV_RATE=0
while true; do
  RATE=$(curl -s "https://api.frankfurter.app/latest?from=AUD&to=USD" | jq -r '.rates.USD')
  if [ "$PREV_RATE" != "0" ]; then
    DELTA=$(echo "$RATE - $PREV_RATE" | bc -l)
    PIPS=$(echo "$DELTA * 10000" | bc -l | cut -d. -f1)
    echo "$(date): AUD/USD = $RATE | Change: $PIPS pips"
  fi
  PREV_RATE=$RATE
  sleep 60
done
```

### Multi-Source Aggregator
```bash
#!/bin/bash
# scripts/aggregate_data.sh
# Fetch from multiple sources, average for accuracy

FRANK=$(curl -s "https://api.frankfurter.app/latest?from=AUD&to=USD" | jq -r '.rates.USD')
EXAPI=$(curl -s "https://open.er-api.com/v6/latest/AUD" | jq -r '.rates.USD')

# Simple average
AVG=$(echo "scale=5; ($FRANK + $EXAPI) / 2" | bc)

echo "Frankfurter: $FRANK"
echo "ExchangeRate: $EXAPI"
echo "Average: $AVG"
```

## Output Format

All fetched data should be stored in JSON format:

```json
{
  "timestamp": "2026-02-02T10:30:00Z",
  "audusd": {
    "rate": 0.6525,
    "source": "frankfurter",
    "previous": 0.6520,
    "change_pips": 5,
    "direction": "up"
  },
  "gold": {
    "price_usd": 2050.50,
    "change_percent": 0.35
  },
  "iron_ore": {
    "price_usd": 128.50,
    "change_percent": 1.2
  },
  "data_quality": "good",
  "latency_ms": 245
}
```

## Error Handling

1. **API Timeout**: Retry with backup source
2. **Rate Limiting**: Implement exponential backoff
3. **Invalid Data**: Validate against expected ranges
4. **Network Failure**: Cache last known good value

```bash
# Retry logic example
fetch_rate() {
  for i in 1 2 3; do
    RATE=$(curl -s --max-time 5 "$1" | jq -r '.rates.USD')
    if [ -n "$RATE" ] && [ "$RATE" != "null" ]; then
      echo $RATE
      return 0
    fi
    sleep $((i * 2))
  done
  return 1
}
```

## Data Quality Checks

- Rate should be between 0.50 and 0.80 for AUD/USD
- Gold should be between 1500 and 3000 USD
- Timestamp should be within last 5 minutes
- Source should be responsive (< 2s latency)
