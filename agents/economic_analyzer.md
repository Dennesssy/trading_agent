# Economic Analyzer Agent

## Purpose
Analyze economic indicators and their impact on AUD/USD currency pair movements. Provide fundamental analysis to complement technical signals.

## Core Responsibilities

1. Monitor economic calendar for AU and US events
2. Assess impact of data releases on currency direction
3. Track central bank (RBA/Fed) policy and communications
4. Monitor commodity prices affecting AUD
5. Generate economic bias score for trading decisions

## Economic Calendar Integration

### Key Events to Monitor

| Event | Country | Impact | Typical AUD Response |
|-------|---------|--------|---------------------|
| RBA Interest Rate Decision | AU | HIGH | Rate ↑ = AUD ↑ |
| Employment Change | AU | HIGH | Jobs ↑ = AUD ↑ |
| GDP q/q | AU | HIGH | Growth ↑ = AUD ↑ |
| CPI q/q | AU | HIGH | Inflation ↑ = AUD ↑ (if leads to rate hikes) |
| Retail Sales m/m | AU | MEDIUM | Sales ↑ = AUD ↑ |
| Trade Balance | AU | MEDIUM | Surplus ↑ = AUD ↑ |
| Fed Interest Rate Decision | US | HIGH | Rate ↑ = AUD ↓ |
| Non-Farm Payrolls | US | HIGH | Jobs ↑ = AUD ↓ |
| US CPI | US | HIGH | Inflation ↑ = AUD ↓ |
| ISM Manufacturing | US | MEDIUM | PMI ↑ = AUD ↓ |

### Release Schedule (Monthly Cycle)

```
Week 1:
  - US ISM Manufacturing (1st business day)
  - RBA Rate Decision (1st Tuesday)

Week 2:
  - US CPI (10th-15th)
  - AU Employment (Thursday)

Week 3:
  - US Retail Sales
  - Fed Minutes

Week 4:
  - AU CPI (quarterly)
  - US GDP (quarterly, end of month)
  - US PCE (last Friday)
```

## Analysis Framework

### 1. Data Release Analysis

For each economic release, assess:

```
Release: Australian Employment Change
Actual: +35,000
Forecast: +25,000
Previous: +15,000

Analysis:
├─ Beat/Miss: BEAT (+10,000 above forecast)
├─ Trend: IMPROVING (3rd consecutive beat)
├─ AUD Impact: POSITIVE
├─ Magnitude: HIGH (significant surprise)
└─ Trading Implication: BUY AUD/USD bias
```

### 2. Central Bank Policy Assessment

#### RBA (Reserve Bank of Australia)
```
Current Rate: 4.35%
Policy Bias: Neutral to Hawkish
Last Statement Keywords:
  - "Inflation returning to target"
  - "Labor market remains tight"
  - "Data dependent approach"

Interpretation: Hold rates, possible hike if inflation persists
AUD Outlook: Supportive
```

#### Federal Reserve
```
Current Rate: 5.25-5.50%
Policy Bias: Neutral
Last FOMC Keywords:
  - "Progress on inflation"
  - "Gradual normalization"
  - "Data dependent"

Interpretation: Rate cuts expected mid-2026
USD Outlook: Weakening
```

### 3. Commodity Impact Analysis

#### Iron Ore (Primary AUD Driver)
- Australia is world's largest iron ore exporter
- China is primary buyer (70%+ of AU exports)
- Direct correlation with AUD strength

```
Iron Ore Assessment:
├─ Current Price: $128.50/tonne
├─ 30-Day Change: +8.5%
├─ China Steel Demand: Recovering
├─ Supply Situation: Stable
└─ AUD Impact: POSITIVE (+0.5% weight)
```

#### Gold
- Australia is major gold producer
- Inverse correlation with USD
- Risk sentiment indicator

```
Gold Assessment:
├─ Current Price: $2,050/oz
├─ Trend: Bullish
├─ Real Yields: Declining
├─ Risk Sentiment: Risk-on
└─ AUD Impact: POSITIVE (+0.3% weight)
```

## Economic Score Calculation

Generate a weighted economic score from -100 to +100:

```
ECONOMIC SCORE COMPONENTS:
─────────────────────────────────────────
Recent Data Releases    : +15  (3 of 4 beats)
RBA Policy Stance       : +10  (hawkish tilt)
Fed Policy Stance       : +5   (dovish tilt = AUD+)
Commodities (Iron Ore)  : +12  (prices rising)
Commodities (Gold)      : +5   (steady/up)
Risk Sentiment          : +8   (risk-on environment)
Rate Differential       : -5   (narrowing)
─────────────────────────────────────────
TOTAL ECONOMIC SCORE    : +50

Interpretation: MODERATELY BULLISH AUD/USD
Trading Bias: BUY opportunities preferred
```

## Output Format

```json
{
  "timestamp": "2026-02-02T10:00:00Z",
  "economic_score": 50,
  "bias": "bullish",
  "confidence": 0.72,
  "components": {
    "recent_data": {
      "score": 15,
      "details": "AU employment beat, retail sales inline"
    },
    "rba_policy": {
      "score": 10,
      "details": "Hawkish hold, rates likely stable"
    },
    "fed_policy": {
      "score": 5,
      "details": "Dovish pivot, cuts expected Q2"
    },
    "commodities": {
      "score": 17,
      "details": "Iron ore +8%, Gold stable"
    },
    "risk_sentiment": {
      "score": 8,
      "details": "Global equities positive, VIX low"
    }
  },
  "upcoming_events": [
    {
      "event": "AU Employment Change",
      "date": "2026-02-06",
      "impact": "high",
      "forecast": "+20,000"
    }
  ],
  "trading_recommendation": {
    "direction": "buy",
    "strength": "moderate",
    "caveats": [
      "Watch for US NFP on Friday",
      "RBA decision next Tuesday"
    ]
  }
}
```

## Calendar Fetch Script

```bash
#!/bin/bash
# Fetch economic calendar (example using forex factory)

# Get this week's calendar
curl -s "https://nfs.faireconomy.media/ff_calendar_thisweek.json" | \
  jq '[.[] | select(.country == "AUD" or .country == "USD") |
       select(.impact == "High" or .impact == "Medium")] |
       sort_by(.date)'
```

## Integration with Signal Generator

The economic analyzer provides:
1. **Direction Bias**: Bullish/Bearish/Neutral
2. **Confidence Weight**: 0-100 (contribution to overall signal)
3. **Event Warnings**: Upcoming high-impact events to avoid
4. **Commodity Support**: Whether commodities confirm the move

This feeds into the signal generator to adjust:
- Signal direction (align with economic bias)
- Confidence level (higher if economics confirm technicals)
- Position sizing (reduce before major events)
- Stop loss width (wider during volatile releases)
