# AUD/USD High-Frequency Trading Agent

Real-time AUD/USD trading signals with live data integration, economic analysis, and technical trend monitoring.

## Quick Start

```bash
# Fetch current AUD/USD rate
./scripts/fetch_audusd.sh

# Generate trading signal
./scripts/generate_signal.sh

# Monitor rates continuously (60s interval, 10 pip alert threshold)
./scripts/monitor_rates.sh 60 10

# Check economic calendar
./scripts/economic_calendar.sh

# Fetch commodity prices
./scripts/fetch_commodities.sh
```

## Structure

```
trading_agent/
├── trading_agent.json      # Configuration and metadata
├── instruction.md          # Main agent instructions
├── README.md               # This file
├── agents/
│   ├── live_data_fetcher.md    # Real-time data collection
│   ├── economic_analyzer.md     # Fundamental analysis
│   ├── technical_analyzer.md    # Technical analysis
│   └── signal_generator.md      # Trading signal generation
├── skills/
│   ├── economic-indicators.md   # Economic data reference
│   └── technical-patterns.md    # Chart patterns reference
├── scripts/
│   ├── fetch_audusd.sh         # Fetch live rates
│   ├── fetch_commodities.sh    # Fetch gold, silver prices
│   ├── monitor_rates.sh        # Continuous monitoring
│   ├── economic_calendar.sh    # Get economic events
│   └── generate_signal.sh      # Generate trading signal
├── data/                        # Live data storage
└── logs/                        # Signal and trade logs
```

## Features

### Live Data Integration
- **Multiple Rate Sources**: Frankfurter API (ECB), ExchangeRate-API
- **Commodity Prices**: Gold, Silver via metals.live
- **Economic Calendar**: Forex Factory feed for AU/US events
- **Rate Monitoring**: Continuous tracking with pip change alerts

### Signal Generation
- Combines economic and technical factors
- Session-aware trading (Sydney, Tokyo, London, New York)
- Automatic position sizing calculations
- Risk/reward ratio targets (1:1, 1:2, 1:3)

### Risk Management
- 1-2% max risk per trade
- High-impact event warnings
- Session volatility adjustments
- Maximum daily trade limits

## Data Sources

| Data | Source | API Key Required |
|------|--------|------------------|
| AUD/USD Rate | Frankfurter (ECB) | No |
| AUD/USD Rate | ExchangeRate-API | No |
| Gold/Silver | metals.live | No |
| Iron Ore | Trading Economics | Yes |
| Economic Calendar | Forex Factory | No |

## Signal Output

```
╔══════════════════════════════════════════════════════════════════╗
║                   AUD/USD TRADING SIGNAL                        ║
╠══════════════════════════════════════════════════════════════════╣
║ ▶ SIGNAL: BUY                                                   ║
║ ▶ CONFIDENCE: HIGH (Score: 72/100)                             ║
║ ▶ SESSION: London/New York Overlap                              ║
╠══════════════════════════════════════════════════════════════════╣
║ CURRENT RATE:    0.6525                                         ║
║ ENTRY:           0.6525                                         ║
║ STOP LOSS:       0.6475 (50 pips)                              ║
║ TAKE PROFIT 1:   0.6575 (+50 pips)  R:R 1:1                    ║
║ TAKE PROFIT 2:   0.6625 (+100 pips) R:R 1:2                    ║
║ TAKE PROFIT 3:   0.6675 (+150 pips) R:R 1:3                    ║
╚══════════════════════════════════════════════════════════════════╝
```

## Trading Sessions (UTC)

| Session | Hours | Volatility | Best For |
|---------|-------|------------|----------|
| Sydney | 22:00-07:00 | Low | Range trading |
| Tokyo | 00:00-09:00 | Medium | Trend following |
| London | 08:00-17:00 | High | Breakouts |
| New York | 13:00-22:00 | High | News trading |
| **Overlap** | 13:00-17:00 | **Peak** | Best opportunities |

## Requirements

- curl
- jq
- bc (basic calculator)
- Optional: terminal-notifier (macOS alerts)

All available via Homebrew:
```bash
brew install curl jq bc terminal-notifier
```

## Extending

### Add Technical Indicators
The signal generator uses a simplified scoring system. For production:
1. Add RSI, MACD, Stochastic calculations
2. Implement proper S/R level detection
3. Use ATR for dynamic stop-loss sizing
4. Add volume profile analysis

### Add Premium Data Sources
For real-time streaming and better iron ore data:
- Alpha Vantage (free tier available)
- Polygon.io
- Trading Economics
- OANDA API

### Add Notifications
The monitor script supports:
- macOS terminal-notifier
- osascript alerts
- Extend with: email, SMS, Telegram, Discord webhooks

## Disclaimer

⚠️ **This is for educational purposes only.** Trading forex carries significant risk. Past performance does not guarantee future results. Always use proper risk management and never trade with money you cannot afford to lose.
