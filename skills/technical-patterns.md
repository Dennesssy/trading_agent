# Technical Patterns Skill - AUD/USD Trading

## Candlestick Patterns

### Single Candle Patterns

#### Doji
```
    │
    │
  ──┼──
    │
    │
```
- **Description**: Open = Close, with wicks
- **Meaning**: Indecision, potential reversal
- **Trading**: Wait for next candle confirmation
- **Reliability**: 50% (needs confirmation)

#### Hammer (Bullish)
```
    ┬
    │
    │
    │
    │
```
- **Description**: Small body at top, long lower wick
- **Location**: After downtrend at support
- **Trading**: Buy on close above hammer high
- **Stop**: Below hammer low
- **Reliability**: 60%

#### Shooting Star (Bearish)
```
    │
    │
    │
    │
    ┴
```
- **Description**: Small body at bottom, long upper wick
- **Location**: After uptrend at resistance
- **Trading**: Sell on close below star low
- **Stop**: Above star high
- **Reliability**: 60%

### Two Candle Patterns

#### Bullish Engulfing
```
  ┌───┐
  │   │
  │ ┬ │
  │ │ │
  └───┘
```
- **Description**: Large bullish candle engulfs previous bearish
- **Location**: At support, end of downtrend
- **Trading**: Buy on close, SL below engulfing low
- **Target**: Previous resistance
- **Reliability**: 65%

#### Bearish Engulfing
```
  ┌───┐
  │ ┴ │
  │   │
  │   │
  └───┘
```
- **Description**: Large bearish candle engulfs previous bullish
- **Location**: At resistance, end of uptrend
- **Trading**: Sell on close, SL above engulfing high
- **Target**: Previous support
- **Reliability**: 65%

#### Tweezer Top (Bearish)
```
  ┬  ┬
  │  │
  │  │
  ┴  ▼
```
- **Description**: Two candles with equal highs
- **Location**: At resistance
- **Trading**: Sell below second candle low
- **Reliability**: 55%

#### Tweezer Bottom (Bullish)
```
  ┬  ▲
  │  │
  │  │
  ┴  ┴
```
- **Description**: Two candles with equal lows
- **Location**: At support
- **Trading**: Buy above second candle high
- **Reliability**: 55%

### Three Candle Patterns

#### Morning Star (Bullish)
```
┬       ▲
│   ─   │
│       │
┴       │
```
- **Description**: Bearish candle, small body, bullish candle
- **Location**: At support, end of downtrend
- **Trading**: Buy on third candle close
- **Stop**: Below second candle low
- **Reliability**: 70%

#### Evening Star (Bearish)
```
┴       │
│   ─   │
│       │
┬       ▼
```
- **Description**: Bullish candle, small body, bearish candle
- **Location**: At resistance, end of uptrend
- **Trading**: Sell on third candle close
- **Stop**: Above second candle high
- **Reliability**: 70%

#### Three White Soldiers (Bullish)
```
      ▲
    ▲ │
  ▲ │ │
  │ │ │
```
- **Description**: Three consecutive bullish candles
- **Location**: After downtrend
- **Trading**: Buy on pullback
- **Caution**: May be overbought
- **Reliability**: 65%

#### Three Black Crows (Bearish)
```
  │ │ │
  ▼ │ │
    ▼ │
      ▼
```
- **Description**: Three consecutive bearish candles
- **Location**: After uptrend
- **Trading**: Sell on pullback
- **Caution**: May be oversold
- **Reliability**: 65%

## Chart Patterns

### Reversal Patterns

#### Double Top
```
     ╱╲      ╱╲
    ╱  ╲    ╱  ╲
   ╱    ╲  ╱    ╲
  ╱      ╲╱      ╲
                  ╲
                   ╲
```
- **Formation Time**: 2-4 weeks
- **Entry**: Break below neckline
- **Target**: Height of pattern projected down
- **Stop**: Above second top
- **Reliability**: 70%
- **AUD/USD Example**: Two tests of 0.6650, break below 0.6550

#### Double Bottom
```
                   ╱
                  ╱
  ╲      ╱╲      ╱
   ╲    ╱  ╲    ╱
    ╲  ╱    ╲  ╱
     ╲╱      ╲╱
```
- **Formation Time**: 2-4 weeks
- **Entry**: Break above neckline
- **Target**: Height of pattern projected up
- **Stop**: Below second bottom
- **Reliability**: 70%

#### Head and Shoulders
```
            ╱╲
     ╱╲    ╱  ╲    ╱╲
    ╱  ╲  ╱    ╲  ╱  ╲
   ╱    ╲╱      ╲╱    ╲
                       ╲
```
- **Formation Time**: 3-6 weeks
- **Entry**: Break below neckline
- **Target**: Head height projected down
- **Stop**: Above right shoulder
- **Reliability**: 75%

#### Inverse Head and Shoulders
```
                       ╱
   ╲    ╱╲      ╱╲    ╱
    ╲  ╱  ╲    ╱  ╲  ╱
     ╲╱    ╲  ╱    ╲╱
            ╲╱
```
- **Formation Time**: 3-6 weeks
- **Entry**: Break above neckline
- **Target**: Head height projected up
- **Stop**: Below right shoulder
- **Reliability**: 75%

### Continuation Patterns

#### Ascending Triangle
```
  ────────────────────
      ╱    ╱    ╱    ╱
     ╱    ╱    ╱
    ╱    ╱
   ╱
```
- **Bias**: Bullish (75%)
- **Entry**: Break above flat resistance
- **Target**: Height of triangle base projected up
- **Stop**: Below last higher low
- **Reliability**: 70%

#### Descending Triangle
```
   ╲
    ╲    ╲
     ╲    ╲    ╲
      ╲    ╲    ╲    ╲
  ────────────────────
```
- **Bias**: Bearish (75%)
- **Entry**: Break below flat support
- **Target**: Height of triangle base projected down
- **Stop**: Above last lower high
- **Reliability**: 70%

#### Symmetrical Triangle
```
       ╲
    ╲   ╲
   ╱ ╲   ╲
  ╱   ╲   ╲
  ╱    ╲
  ╱     ╲
```
- **Bias**: Continuation (65%)
- **Entry**: Break in direction of prior trend
- **Target**: Widest part projected
- **Stop**: Opposite side of triangle
- **Reliability**: 60%

#### Bull Flag
```
  ┌─────╲
  │      ╲
  │       ╲
  │      ╱
  └─────╱
  ▲
  │
  │
```
- **Description**: Strong rally, then consolidation down
- **Entry**: Break above flag upper line
- **Target**: Flagpole height projected up
- **Stop**: Below flag low
- **Reliability**: 65%

#### Bear Flag
```
  │
  │
  ▼
  ┌─────╱
  │    ╱
  │   ╱
  │    ╲
  └─────╲
```
- **Description**: Strong drop, then consolidation up
- **Entry**: Break below flag lower line
- **Target**: Flagpole height projected down
- **Stop**: Above flag high
- **Reliability**: 65%

## Support & Resistance

### Types of Levels

#### Psychological Levels
- Round numbers: 0.6500, 0.6600, 0.6700
- Half levels: 0.6550, 0.6650, 0.6750
- Quarter levels: 0.6525, 0.6575, 0.6625
- **Impact**: Stronger at round numbers

#### Swing Levels
- Previous swing highs = Resistance
- Previous swing lows = Support
- Multiple tests = Stronger level
- Recent levels = More relevant

#### Fibonacci Levels
```
From swing low to swing high:
  0.0%   - Swing Low
  23.6%  - Minor support
  38.2%  - Common retracement
  50.0%  - Major level
  61.8%  - Golden ratio (strongest)
  78.6%  - Deep retracement
  100.0% - Swing High
```

### Level Strength Assessment

| Factor | Strength Increase |
|--------|-------------------|
| Multiple tests | +20% per test |
| Confluence with Fib | +15% |
| Psychological number | +10% |
| Volume spike at level | +15% |
| Higher timeframe level | +20% |

## Trend Analysis

### Trend Definition
```
UPTREND:
  Higher Highs (HH) and Higher Lows (HL)

        HH
       ╱╲
      ╱  ╲   HH
     ╱    ╲ ╱╲
    ╱  HL  ╲  ╲
   ╱        ╲  ╲
  ╱     HL   ╲

DOWNTREND:
  Lower Highs (LH) and Lower Lows (LL)

  ╲     LH   ╱
   ╲        ╱  ╱
    ╲  LL  ╱  ╱
     ╲    ╱ ╲╱
      ╲  ╱   LL
       ╲╱
        LL
```

### Trend Strength

| Indicator | Measurement |
|-----------|-------------|
| ADX < 20 | No trend (range) |
| ADX 20-25 | Weak trend |
| ADX 25-50 | Strong trend |
| ADX 50-75 | Very strong trend |
| ADX > 75 | Extreme (potential exhaustion) |

### Moving Average Trend Filter
```
BULLISH:
  Price > EMA 20 > EMA 50 > EMA 200

BEARISH:
  Price < EMA 20 < EMA 50 < EMA 200

TRANSITION:
  EMAs tangled/crossing = Trend change possible
```

## Quick Pattern Reference

### For BUY Signals
1. Bullish Engulfing at support
2. Hammer at support
3. Morning Star at support
4. Double Bottom neckline break
5. Inverse H&S neckline break
6. Ascending Triangle breakout
7. Bull Flag breakout

### For SELL Signals
1. Bearish Engulfing at resistance
2. Shooting Star at resistance
3. Evening Star at resistance
4. Double Top neckline break
5. H&S neckline break
6. Descending Triangle breakdown
7. Bear Flag breakdown

### Pattern + Level = Higher Probability
```
BEST SETUPS (70%+ probability):
  • Bullish pattern + Key support + Oversold RSI
  • Bearish pattern + Key resistance + Overbought RSI
  • Pattern + Multiple timeframe confluence
  • Pattern + Economic catalyst alignment
```
