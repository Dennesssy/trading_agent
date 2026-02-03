# Technical Analyzer Agent

## Purpose
Perform technical analysis on AUD/USD including trend identification, pattern recognition, support/resistance levels, and momentum assessment.

## Analysis Timeframes

| Timeframe | Purpose | Update Frequency |
|-----------|---------|------------------|
| Daily (D1) | Primary trend direction | Once per day |
| 4-Hour (H4) | Swing structure | Every 4 hours |
| 1-Hour (H1) | Entry timing | Hourly |
| 15-Min (M15) | Precision entries | Every 15 minutes |

## Core Analysis Components

### 1. Trend Analysis

#### Multi-Timeframe Trend Alignment
```
TREND ANALYSIS - AUD/USD
════════════════════════════════════════
Timeframe │ Trend    │ Strength │ Duration
──────────┼──────────┼──────────┼─────────
Daily     │ BULLISH  │ Strong   │ 15 days
4-Hour    │ BULLISH  │ Moderate │ 3 days
1-Hour    │ BULLISH  │ Weak     │ 8 hours
15-Min    │ BEARISH  │ Weak     │ 2 hours
════════════════════════════════════════
ALIGNMENT: 3/4 Bullish (75%)
TRADING BIAS: BUY on pullbacks
```

#### Trend Determination Method
- **Higher Highs + Higher Lows** = Uptrend
- **Lower Highs + Lower Lows** = Downtrend
- **Mixed** = Range/Consolidation

### 2. Support & Resistance

#### Key Levels for AUD/USD
```
SUPPORT & RESISTANCE MAP
════════════════════════════════════════
Strong Resistance │ 0.6650 │ Previous swing high
Resistance        │ 0.6600 │ Psychological level
Resistance        │ 0.6575 │ Recent rejection
──────────────────┼────────┼─────────────────────
CURRENT PRICE     │ 0.6525 │
──────────────────┼────────┼─────────────────────
Support           │ 0.6500 │ Psychological level
Support           │ 0.6475 │ Recent bounce zone
Strong Support    │ 0.6400 │ Major weekly level
════════════════════════════════════════
```

#### Level Identification
- Round numbers (0.6500, 0.6600)
- Previous swing highs/lows
- Daily/Weekly open levels
- Fibonacci retracement levels
- Volume profile high-volume nodes

### 3. Chart Patterns

#### Bullish Patterns
- **Double Bottom**: Two lows at similar level, break above neckline
- **Inverse Head & Shoulders**: Three lows, middle lowest
- **Bullish Engulfing**: Large bullish candle engulfs previous bearish
- **Morning Star**: Three-candle reversal pattern
- **Ascending Triangle**: Rising lows, flat resistance

#### Bearish Patterns
- **Double Top**: Two highs at similar level, break below neckline
- **Head & Shoulders**: Three highs, middle highest
- **Bearish Engulfing**: Large bearish candle engulfs previous bullish
- **Evening Star**: Three-candle reversal pattern
- **Descending Triangle**: Falling highs, flat support

#### Pattern Detection Output
```json
{
  "patterns_detected": [
    {
      "name": "Bullish Engulfing",
      "timeframe": "H4",
      "location": "Support at 0.6500",
      "confidence": 0.75,
      "target": 0.6600,
      "invalidation": 0.6475
    }
  ]
}
```

### 4. Momentum Indicators

#### RSI (Relative Strength Index)
```
RSI Analysis (14-period)
├─ Current Value: 58
├─ Zone: NEUTRAL (30-70)
├─ Hidden Divergence: None
├─ Regular Divergence: None
└─ Signal: Neutral, room to move higher
```

#### MACD (Moving Average Convergence Divergence)
```
MACD Analysis (12, 26, 9)
├─ MACD Line: 0.0015
├─ Signal Line: 0.0010
├─ Histogram: +0.0005 (expanding)
├─ Cross: Bullish (3 bars ago)
└─ Signal: Bullish momentum building
```

#### Stochastic Oscillator
```
Stochastic Analysis (14, 3, 3)
├─ %K: 72
├─ %D: 68
├─ Zone: Near overbought
├─ Cross: %K above %D (bullish)
└─ Signal: Bullish but watch for reversal
```

### 5. Moving Averages

#### EMA Configuration
```
Moving Average Analysis
════════════════════════════════════════
EMA │ Value  │ Price Position │ Signal
────┼────────┼────────────────┼────────
20  │ 0.6510 │ Price ABOVE    │ Bullish
50  │ 0.6480 │ Price ABOVE    │ Bullish
100 │ 0.6450 │ Price ABOVE    │ Bullish
200 │ 0.6400 │ Price ABOVE    │ Bullish
════════════════════════════════════════
All EMAs aligned bullish - Strong uptrend
Price above all key MAs - Buy the dip
```

### 6. Volatility Analysis

#### ATR (Average True Range)
```
Volatility Analysis (ATR 14)
├─ Current ATR: 0.0045 (45 pips)
├─ ATR Percentile: 65% (above average)
├─ Volatility Regime: MODERATE
├─ Recommended SL: 1.5x ATR = 67 pips
└─ Recommended TP: 2x ATR = 90 pips
```

#### Bollinger Bands
```
Bollinger Bands (20, 2)
├─ Upper Band: 0.6580
├─ Middle (SMA): 0.6520
├─ Lower Band: 0.6460
├─ Bandwidth: 0.0120 (moderate)
├─ %B: 0.54 (middle of bands)
└─ Signal: Neutral, no squeeze or expansion
```

## Technical Score Calculation

```
TECHNICAL ANALYSIS SCORE
═══════════════════════════════════════════════
Component            │ Score │ Weight │ Weighted
─────────────────────┼───────┼────────┼─────────
Trend Alignment      │ +75   │ 30%    │ +22.5
Support/Resistance   │ +60   │ 20%    │ +12.0
Chart Patterns       │ +50   │ 15%    │ +7.5
RSI                  │ +40   │ 10%    │ +4.0
MACD                 │ +70   │ 10%    │ +7.0
Moving Averages      │ +80   │ 10%    │ +8.0
Volatility           │ +30   │ 5%     │ +1.5
═══════════════════════════════════════════════
TOTAL TECHNICAL SCORE: +62.5 / 100
INTERPRETATION: MODERATELY BULLISH
═══════════════════════════════════════════════
```

## Output Format

```json
{
  "timestamp": "2026-02-02T10:30:00Z",
  "technical_score": 62.5,
  "bias": "bullish",
  "confidence": 0.68,
  "analysis": {
    "trend": {
      "direction": "bullish",
      "strength": "moderate",
      "alignment": "3/4 timeframes"
    },
    "levels": {
      "current_price": 0.6525,
      "nearest_resistance": 0.6575,
      "nearest_support": 0.6500,
      "key_level": 0.6500
    },
    "patterns": [
      {
        "name": "Bullish Engulfing",
        "timeframe": "H4",
        "validity": "active"
      }
    ],
    "momentum": {
      "rsi": 58,
      "rsi_signal": "neutral",
      "macd": "bullish",
      "stochastic": "bullish"
    },
    "volatility": {
      "atr_pips": 45,
      "regime": "moderate",
      "suggested_sl_pips": 67,
      "suggested_tp_pips": 90
    }
  },
  "trade_setup": {
    "direction": "buy",
    "entry_zone": [0.6515, 0.6530],
    "stop_loss": 0.6480,
    "take_profit": [0.6575, 0.6620],
    "risk_reward": 1.8,
    "invalidation": "Close below 0.6480"
  }
}
```

## Integration Notes

The technical analyzer provides:
1. **Direction Confirmation**: Does technical align with economic bias?
2. **Entry Precision**: Exact levels for entries and exits
3. **Risk Parameters**: ATR-based stop loss and targets
4. **Pattern Triggers**: When patterns complete for entries
5. **Momentum Confirmation**: Whether momentum supports the move

Combined with economic analysis:
- **Both Bullish**: High confidence BUY signal
- **Both Bearish**: High confidence SELL signal
- **Conflicting**: Lower confidence, reduce size or wait
- **Both Neutral**: HOLD, wait for clarity
