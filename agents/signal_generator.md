# Signal Generator Agent

## Purpose
Combine all analysis inputs (live data, economic, technical) to generate actionable BUY/SELL/HOLD signals with precise entry, stop loss, and take profit levels.

## Input Sources

1. **Live Data Fetcher**: Current rate, momentum, data quality
2. **Economic Analyzer**: Fundamental bias, score, upcoming events
3. **Technical Analyzer**: Trend, patterns, levels, momentum indicators

## Signal Generation Algorithm

### Step 1: Collect Inputs

```python
inputs = {
    "current_rate": 0.6525,
    "economic_score": 50,      # -100 to +100
    "technical_score": 62.5,   # 0 to 100
    "economic_bias": "bullish",
    "technical_bias": "bullish",
    "atr_pips": 45,
    "nearest_support": 0.6500,
    "nearest_resistance": 0.6575,
    "upcoming_high_impact": False,
    "current_session": "london",
    "session_volatility": "high"
}
```

### Step 2: Calculate Combined Score

```
SIGNAL SCORE CALCULATION
════════════════════════════════════════════════
Component           │ Raw    │ Weight │ Weighted
────────────────────┼────────┼────────┼──────────
Economic Score      │ +50    │ 40%    │ +20.0
Technical Score     │ +62.5  │ 50%    │ +31.25
Session Factor      │ +10    │ 10%    │ +1.0
────────────────────┼────────┼────────┼──────────
COMBINED SCORE      │        │ 100%   │ +52.25
════════════════════════════════════════════════
```

### Step 3: Determine Signal Direction

| Combined Score | Signal Direction |
|---------------|-----------------|
| +60 to +100 | Strong BUY |
| +30 to +60 | Moderate BUY |
| -30 to +30 | HOLD |
| -60 to -30 | Moderate SELL |
| -100 to -60 | Strong SELL |

### Step 4: Calculate Confidence

```python
def calculate_confidence(inputs):
    base_confidence = abs(combined_score) / 100

    # Adjustments
    if economic_bias == technical_bias:
        base_confidence += 0.10  # Alignment bonus
    else:
        base_confidence -= 0.15  # Conflict penalty

    if upcoming_high_impact:
        base_confidence -= 0.20  # Event uncertainty

    if session_volatility == "low":
        base_confidence -= 0.05  # Low liquidity

    return min(max(base_confidence, 0.20), 0.95)
```

### Step 5: Calculate Entry/Exit Levels

```python
def calculate_levels(direction, current_rate, atr_pips, support, resistance):
    if direction == "BUY":
        entry_low = max(current_rate - 0.0010, support)
        entry_high = current_rate + 0.0005
        stop_loss = entry_low - (atr_pips * 0.0001 * 1.0)  # 1x ATR below
        tp1 = entry_high + (atr_pips * 0.0001 * 1.0)  # 1:1 R:R
        tp2 = entry_high + (atr_pips * 0.0001 * 2.0)  # 1:2 R:R
        tp3 = min(entry_high + (atr_pips * 0.0001 * 3.0), resistance)
    else:  # SELL
        entry_low = current_rate - 0.0005
        entry_high = min(current_rate + 0.0010, resistance)
        stop_loss = entry_high + (atr_pips * 0.0001 * 1.0)
        tp1 = entry_low - (atr_pips * 0.0001 * 1.0)
        tp2 = entry_low - (atr_pips * 0.0001 * 2.0)
        tp3 = max(entry_low - (atr_pips * 0.0001 * 3.0), support)

    return entry_low, entry_high, stop_loss, [tp1, tp2, tp3]
```

### Step 6: Risk/Reward Validation

```python
def validate_risk_reward(entry, stop_loss, take_profit):
    risk_pips = abs(entry - stop_loss) * 10000
    reward_pips = abs(take_profit[0] - entry) * 10000

    risk_reward = reward_pips / risk_pips

    if risk_reward < 1.5:
        return False, "Risk/Reward below minimum 1:1.5"

    return True, f"Risk/Reward acceptable at 1:{risk_reward:.1f}"
```

## Signal Output Template

```
╔══════════════════════════════════════════════════════════════════╗
║                   AUD/USD TRADING SIGNAL                        ║
║                   Generated: 2026-02-02 10:30 UTC               ║
╠══════════════════════════════════════════════════════════════════╣
║ ▶ SIGNAL: BUY                                                   ║
║ ▶ CONFIDENCE: 72% ████████▒▒ HIGH                              ║
║ ▶ SESSION: London (High Volatility)                            ║
╠══════════════════════════════════════════════════════════════════╣
║                        TRADE SETUP                               ║
╠══════════════════════════════════════════════════════════════════╣
║ CURRENT RATE:    0.6525                                         ║
║                                                                  ║
║ ENTRY ZONE:      0.6515 - 0.6530                               ║
║ ENTRY TYPE:      Limit Order at 0.6520 (preferred)             ║
║                                                                  ║
║ STOP LOSS:       0.6475 (-50 pips from entry)                  ║
║                                                                  ║
║ TAKE PROFIT 1:   0.6570 (+50 pips)  R:R 1:1  ← Close 50%       ║
║ TAKE PROFIT 2:   0.6620 (+100 pips) R:R 1:2  ← Close 30%       ║
║ TAKE PROFIT 3:   0.6670 (+150 pips) R:R 1:3  ← Close 20%       ║
╠══════════════════════════════════════════════════════════════════╣
║                     ANALYSIS SUMMARY                             ║
╠══════════════════════════════════════════════════════════════════╣
║ ECONOMIC (40%):                                                  ║
║ ├─ Score: +50/100 (Moderately Bullish)                         ║
║ ├─ RBA: Hawkish hold expected                                  ║
║ ├─ Fed: Dovish, rate cuts Q2 2026                              ║
║ └─ Commodities: Iron ore +2.3%, Gold stable                    ║
║                                                                  ║
║ TECHNICAL (50%):                                                ║
║ ├─ Score: +62.5/100 (Bullish)                                  ║
║ ├─ Trend: Bullish on D1, H4, H1                                ║
║ ├─ Pattern: Bullish engulfing on H4                            ║
║ ├─ RSI: 58 (Neutral, room to rise)                             ║
║ ├─ MACD: Bullish crossover confirmed                           ║
║ └─ S/R: Bounced from 0.6500 support                            ║
║                                                                  ║
║ SESSION (10%):                                                   ║
║ └─ London session: High liquidity, optimal for entries         ║
╠══════════════════════════════════════════════════════════════════╣
║                       RATIONALE                                  ║
╠══════════════════════════════════════════════════════════════════╣
║ Price has bounced strongly from the key 0.6500 support level   ║
║ with a bullish engulfing pattern on the 4-hour chart. Both     ║
║ economic and technical factors align bullish. RBA is expected  ║
║ to maintain hawkish stance while Fed pivots dovish, supporting ║
║ AUD strength. Iron ore prices rising provide additional        ║
║ tailwind. Entry on pullback to 0.6520 offers optimal R:R.      ║
╠══════════════════════════════════════════════════════════════════╣
║                       RISK WARNINGS                              ║
╠══════════════════════════════════════════════════════════════════╣
║ ⚠️  US NFP release Friday - reduce position 50%                ║
║ ⚠️  RBA decision Tuesday - consider closing before             ║
║ ⚠️  If price closes below 0.6475, signal invalidated           ║
╠══════════════════════════════════════════════════════════════════╣
║                    POSITION SIZING                               ║
╠══════════════════════════════════════════════════════════════════╣
║ Risk per trade: 1% of account                                   ║
║ Stop distance: 50 pips                                          ║
║                                                                  ║
║ If account = $10,000 and risk = 1% ($100):                     ║
║ Position size = $100 / (50 pips × $0.10) = 0.20 lots           ║
╚══════════════════════════════════════════════════════════════════╝
```

## JSON Output Format

```json
{
  "signal_id": "AUDUSD_2026020210300001",
  "timestamp": "2026-02-02T10:30:00Z",
  "currency_pair": "AUD/USD",
  "signal": {
    "direction": "BUY",
    "confidence": 0.72,
    "confidence_level": "HIGH",
    "session": "london"
  },
  "trade_setup": {
    "current_rate": 0.6525,
    "entry_zone": {
      "low": 0.6515,
      "high": 0.6530,
      "preferred": 0.6520,
      "type": "limit"
    },
    "stop_loss": {
      "price": 0.6475,
      "pips": 50,
      "reason": "Below recent swing low + ATR buffer"
    },
    "take_profit": [
      {"level": 1, "price": 0.6570, "pips": 50, "rr": 1.0, "close_percent": 50},
      {"level": 2, "price": 0.6620, "pips": 100, "rr": 2.0, "close_percent": 30},
      {"level": 3, "price": 0.6670, "pips": 150, "rr": 3.0, "close_percent": 20}
    ],
    "risk_reward": 2.0,
    "invalidation": {
      "price": 0.6475,
      "condition": "Daily close below"
    }
  },
  "analysis": {
    "economic": {
      "score": 50,
      "bias": "bullish",
      "key_factors": [
        "RBA hawkish stance",
        "Fed dovish pivot",
        "Iron ore +2.3%"
      ]
    },
    "technical": {
      "score": 62.5,
      "bias": "bullish",
      "key_factors": [
        "Bounce from 0.6500 support",
        "Bullish engulfing H4",
        "MACD bullish crossover"
      ]
    },
    "combined_score": 52.25
  },
  "warnings": [
    {
      "type": "event",
      "description": "US NFP Friday",
      "recommendation": "Reduce position 50%"
    },
    {
      "type": "event",
      "description": "RBA decision Tuesday",
      "recommendation": "Consider closing"
    }
  ],
  "position_sizing": {
    "risk_percent": 1,
    "example_account": 10000,
    "risk_amount": 100,
    "stop_pips": 50,
    "position_lots": 0.20
  }
}
```

## Signal Validation Checklist

Before outputting signal, verify:

- [ ] Economic and technical biases are compatible (or clearly explain conflict)
- [ ] Risk/Reward ratio is at least 1:1.5
- [ ] No high-impact events within 30 minutes
- [ ] Stop loss is below/above logical structure (not arbitrary)
- [ ] Take profit targets are at realistic resistance/support levels
- [ ] Session has adequate liquidity for the trade
- [ ] Spread is within acceptable range (< 3 pips)
- [ ] Combined confidence is at least 50%

## Signal Frequency Rules

- Generate maximum 1 signal per hour per direction
- Require 4-hour gap after signal hits stop loss
- No signals 30 minutes before/after high-impact news
- Maximum 10 signals per trading day
- Require minimum 50% confidence to issue signal
