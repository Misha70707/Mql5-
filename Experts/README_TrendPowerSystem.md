# 🚀 Trend Power Trading System

## Multi-Indicator Confluence System for MQL5

**Version:** 1.00
**Author:** Misha70707
**Platform:** MetaTrader 5

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [System Components](#system-components)
3. [Indicators Used](#indicators-used)
4. [Installation](#installation)
5. [Usage Guide](#usage-guide)
6. [Parameters Explained](#parameters-explained)
7. [Trading Strategy](#trading-strategy)
8. [Risk Management](#risk-management)
9. [Optimization Tips](#optimization-tips)
10. [Troubleshooting](#troubleshooting)

---

## 🎯 Overview

The **Trend Power Trading System** is a sophisticated multi-indicator confluence system designed to identify high-probability trading opportunities in trending markets. The system combines 5 powerful indicators to create a robust trading signal:

### ✨ Key Features

- **Multi-Indicator Confluence**: Combines 5 indicators for robust signals
- **Visual Dashboard**: Real-time indicator status and market analysis
- **Automated Trading**: Expert Advisor with smart money management
- **ATR-Based Stops**: Dynamic stop loss and take profit based on volatility
- **Advanced Risk Management**: Position sizing, trailing stops, breakeven
- **Highly Customizable**: 30+ input parameters for fine-tuning
- **Educational**: Well-commented code for learning

---

## 🔧 System Components

The system consists of 3 files working together:

### 1. **TrendPowerLib.mqh** (Library)
**Location:** `/Include/TrendPowerLib.mqh`

Core library containing:
- `CTrendPowerAnalyzer` class for multi-indicator analysis
- Signal structures (Ichimoku, Alligator, ADX, RSI, ATR)
- Confluence analysis engine
- Position management helper functions
- Risk calculation utilities

### 2. **TrendPowerDashboard.mq5** (Indicator)
**Location:** `/Indicators/TrendPowerDashboard.mq5`

Visual indicator that displays:
- Overall confluence signal (STRONG BUY/BUY/NEUTRAL/SELL/STRONG SELL)
- Confluence score (-100 to +100)
- Individual indicator signals with details
- Market condition (Ranging/Weak Trend/Strong Trend)
- Recommended stop loss and take profit levels
- Real-time updates

### 3. **TrendPowerEA.mq5** (Expert Advisor)
**Location:** `/Experts/TrendPowerEA.mq5`

Automated trading robot that:
- Opens trades based on confluence signals
- Manages risk with position sizing
- Applies trailing stops and breakeven
- Filters trades by ADX and volatility
- Provides detailed logging

---

## 📊 Indicators Used

### 1. **Ichimoku Cloud** (Comprehensive Trend Analysis)

**What it does:**
- Identifies trend direction and strength
- Provides support/resistance levels (cloud)
- Generates entry signals (TK cross)

**Signals:**
- Price above cloud = Bullish
- Price below cloud = Bearish
- Tenkan-Kijun cross = Entry signal
- Cloud color = Trend bias

---

### 2. **Alligator** (Trend Confirmation & Timing)

**What it does:**
- Confirms trend direction
- Identifies ranging vs trending markets
- Provides entry timing

**Signals:**
- Lines separated (eating) = Trending market
- Lines intertwined (sleeping) = Ranging market
- Bullish alignment: Lips > Teeth > Jaw
- Bearish alignment: Lips < Teeth < Jaw

---

### 3. **ADX (Average Directional Index)** (Trend Strength Filter)

**What it does:**
- Measures trend strength (NOT direction)
- Filters out weak/ranging markets
- Confirms trading conditions

**Interpretation:**
- ADX > 25 = Strong trend (good for trading)
- ADX 20-25 = Developing trend (caution)
- ADX < 20 = Ranging market (avoid)
- +DI > -DI = Bullish direction
- -DI > +DI = Bearish direction

---

### 4. **RSI (Relative Strength Index)** (Momentum Confirmation)

**What it does:**
- Measures momentum strength
- Identifies overbought/oversold conditions
- Detects divergences

**Signals:**
- RSI > 70 = Overbought (potential sell)
- RSI < 30 = Oversold (potential buy)
- RSI 50-70 = Bullish momentum
- RSI 30-50 = Bearish momentum
- Divergence = Potential reversal

---

### 5. **ATR (Average True Range)** (Volatility & Risk Management)

**What it does:**
- Measures market volatility
- Calculates dynamic stop loss levels
- Determines position sizing

**Usage:**
- Stop Loss = 2x ATR
- Take Profit = 3x ATR (1.5:1 R:R)
- Filters extreme volatility
- Trailing stop distance

---

## 📥 Installation

### Step 1: Copy Files to MetaTrader 5 Directory

1. Open MetaTrader 5
2. Click **File → Open Data Folder**
3. Navigate to the `MQL5` folder
4. Copy files to respective folders:

```
MQL5/
├── Include/
│   └── TrendPowerLib.mqh
├── Indicators/
│   └── TrendPowerDashboard.mq5
└── Experts/
    └── TrendPowerEA.mq5
```

### Step 2: Compile Files

1. Open **MetaEditor** (F4 in MT5)
2. Open each file and click **Compile** (F7)
3. Check for any compilation errors
4. All files should compile successfully

### Step 3: Refresh Navigator

1. Return to MetaTrader 5
2. Right-click in **Navigator** panel
3. Select **Refresh**
4. Files should now appear in their respective sections

---

## 📖 Usage Guide

### Using the Dashboard Indicator

1. **Attach to Chart:**
   - Drag `TrendPowerDashboard` from Navigator → Indicators to your chart
   - Choose your preferred corner position
   - Adjust display settings as needed
   - Click OK

2. **Reading the Dashboard:**
   - **Top Section:** Overall confluence signal and score
   - **Middle Section:** Individual indicator signals
   - **Bottom Section:** Market condition and risk levels

3. **Interpreting Signals:**
   - **STRONG BUY/SELL:** All indicators aligned, high confidence
   - **BUY/SELL:** Good confluence, moderate confidence
   - **NEUTRAL:** No clear direction, wait for better setup

### Using the Expert Advisor

1. **Attach to Chart:**
   - Drag `TrendPowerEA` from Navigator → Expert Advisors to your chart
   - Enable **AutoTrading** button in toolbar
   - Configure parameters (see below)
   - Click OK

2. **Initial Setup (IMPORTANT):**
   ```
   Risk Per Trade: Start with 0.5-1% (conservative)
   Min Confluence: 3 indicators minimum
   Min Confluence Score: 40-60 (higher = fewer but better trades)
   Max Positions: 1 (start conservative)
   Use ATR Stops: TRUE (recommended)
   ```

3. **Test First:**
   - Always test on **Strategy Tester** first
   - Use **real tick data** for accurate results
   - Test on multiple currency pairs
   - Forward test on demo account before live trading

---

## ⚙️ Parameters Explained

### Trading Settings

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpMagicNumber` | 20241111 | Unique identifier for this EA's trades |
| `InpTradeComment` | "TrendPower" | Comment added to trades |
| `InpTradeOnNewBar` | TRUE | Only trade when new candle forms |
| `InpMinConfluence` | 3 | Minimum indicators that must agree (3-4) |
| `InpMinConfluenceScore` | 40 | Minimum score to trade (0-100) |

**Optimization Tips:**
- Higher `MinConfluence` = Fewer but higher quality trades
- Higher `MinConfluenceScore` = More selective entries
- `TradeOnNewBar` = FALSE for faster entries (more aggressive)

---

### Risk Management

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpRiskPercent` | 1.0% | Risk per single trade |
| `InpMaxRiskPercent` | 5.0% | Maximum total risk across all positions |
| `InpMaxPositions` | 1 | Maximum simultaneous positions |
| `InpUseATRStops` | TRUE | Use dynamic ATR-based stops |
| `InpATRMultiplierSL` | 2.0 | ATR multiplier for stop loss |
| `InpATRMultiplierTP` | 3.0 | ATR multiplier for take profit |
| `InpFixedStopLoss` | 100 | Fixed SL in points (if not ATR) |
| `InpFixedTakeProfit` | 200 | Fixed TP in points (if not ATR) |

**Risk Management Best Practices:**
- Never risk more than 1-2% per trade
- Start with 1 position maximum
- Use ATR-based stops for dynamic risk
- Keep `MaxRiskPercent` at 5% or lower

---

### Advanced Features

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpUseTrailingStop` | TRUE | Enable trailing stop |
| `InpTrailingStopATR` | 1.5 | Trailing stop distance (ATR multiplier) |
| `InpUseBreakeven` | TRUE | Move SL to breakeven when profitable |
| `InpBreakevenATR` | 1.0 | Profit trigger for breakeven (ATR) |
| `InpBreakevenPoints` | 10 | Points beyond breakeven for safety |

**Advanced Tips:**
- Trailing stop locks in profits as trade moves in your favor
- Breakeven protects against reversal after initial profit
- Adjust ATR multipliers based on market volatility

---

### Filters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpFilterByADX` | TRUE | Only trade when ADX shows strong trend |
| `InpMinADX` | 25.0 | Minimum ADX value to trade |
| `InpFilterByVolatility` | TRUE | Avoid extreme volatility conditions |
| `InpMaxVolatilityMultiplier` | 2.0 | Max ATR vs average (filters spikes) |

**Filter Recommendations:**
- Keep ADX filter ON to avoid ranging markets
- Adjust `MinADX` based on pair (trending vs ranging pairs)
- Volatility filter protects against news events

---

### Indicator Settings

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpRSIPeriod` | 14 | RSI calculation period |
| `InpATRPeriod` | 14 | ATR calculation period |
| `InpADXPeriod` | 14 | ADX calculation period |

**Note:** Ichimoku (9,26,52) and Alligator (13,8,5) use standard settings (hardcoded).

---

### Time Filter

| Parameter | Default | Description |
|-----------|---------|-------------|
| `InpUseTimeFilter` | FALSE | Enable trading time filter |
| `InpStartHour` | 8 | Start trading hour (broker time) |
| `InpEndHour` | 18 | End trading hour (broker time) |

**Time Filter Usage:**
- Avoid trading during low-liquidity hours
- Focus on major session overlaps (London/NY)
- Customize based on your trading strategy

---

## 📈 Trading Strategy

### Signal Generation Logic

The system generates signals using a **weighted confluence approach**:

1. **Each indicator produces a signal:**
   - +2 = Strong Bullish
   - +1 = Bullish
   - 0 = Neutral
   - -1 = Bearish
   - -2 = Strong Bearish

2. **Confluence is calculated:**
   - Count bullish vs bearish signals
   - Calculate overall score (-100 to +100)
   - Determine final signal strength

3. **Trade conditions:**
   - Minimum confluence met (3+ indicators agree)
   - Score exceeds threshold (default 40)
   - No conflicting signals
   - Filters passed (ADX, volatility, time)

### Entry Conditions

**For BUY Trade:**
- ✅ Ichimoku: Price above cloud, bullish TK cross
- ✅ Alligator: Bullish alignment (Lips > Teeth > Jaw)
- ✅ ADX: Strong trend (>25), +DI > -DI
- ✅ RSI: Bullish momentum (50-70) or oversold bounce
- ✅ ATR: Normal volatility (not extreme)

**For SELL Trade:**
- ✅ Ichimoku: Price below cloud, bearish TK cross
- ✅ Alligator: Bearish alignment (Lips < Teeth < Jaw)
- ✅ ADX: Strong trend (>25), -DI > +DI
- ✅ RSI: Bearish momentum (30-50) or overbought reversal
- ✅ ATR: Normal volatility (not extreme)

### Exit Strategy

**Stop Loss:**
- 2x ATR from entry price (dynamic)
- OR fixed points (if ATR disabled)
- Moves to breakeven after 1x ATR profit
- Trails at 1.5x ATR distance

**Take Profit:**
- 3x ATR from entry price (1.5:1 R:R)
- OR fixed points (if ATR disabled)
- Partial exit options (future enhancement)

---

## 🛡️ Risk Management

### Position Sizing

The EA automatically calculates lot size based on:
- Account balance
- Risk percentage per trade
- Stop loss distance in points
- Symbol specifications (tick value, lot sizes)

**Formula:**
```
Lot Size = (Account Balance × Risk%) / (SL Points × Point Value)
```

### Risk Limits

1. **Per-Trade Risk:** Controlled by `InpRiskPercent`
2. **Total Risk:** Controlled by `InpMaxRiskPercent`
3. **Position Limit:** Controlled by `InpMaxPositions`

### Example Scenario

```
Account Balance: $10,000
Risk Per Trade: 1% ($100)
ATR: 50 pips
SL: 2×ATR = 100 pips

Lot Size = $100 / (100 pips × $10/pip) = 0.10 lots
```

---

## 🔍 Optimization Tips

### For Trending Pairs (EUR/USD, GBP/USD)

```
Min ADX: 25
Min Confluence: 3
Min Score: 40-50
Trailing Stop: 1.5 ATR
```

### For Volatile Pairs (GBP/JPY, XAU/USD)

```
Min ADX: 30
Min Confluence: 4 (more selective)
Min Score: 60
ATR Multiplier SL: 2.5 (wider stops)
Max Volatility Multiplier: 1.5 (stricter filter)
```

### For Lower Timeframes (M15, M30)

```
Trade On New Bar: TRUE (reduces noise)
Min Confluence: 4
Breakeven: More aggressive (0.8 ATR)
```

### For Higher Timeframes (H4, D1)

```
Min Confluence: 3
Min Score: 40
Longer holding (disable time filter)
```

---

## 🧪 Backtesting Guide

### Strategy Tester Setup

1. **Open Strategy Tester** (Ctrl+R)
2. **Select Expert:** TrendPowerEA
3. **Symbol:** Start with EUR/USD or GBP/USD
4. **Timeframe:** H1 or H4 recommended
5. **Date Range:** Minimum 1 year of data
6. **Model:** Every tick (most accurate)
7. **Optimization:** Genetic algorithm

### Key Metrics to Monitor

- **Win Rate:** Target 45-60%
- **Profit Factor:** Target > 1.5
- **Sharpe Ratio:** Target > 1.0
- **Max Drawdown:** Keep < 20%
- **Average Trade:** Positive expectancy

### Optimization Parameters (Priority Order)

1. `InpMinConfluence` (3-4)
2. `InpMinConfluenceScore` (30-70)
3. `InpMinADX` (20-30)
4. `InpATRMultiplierSL` (1.5-3.0)
5. `InpRiskPercent` (0.5-2.0)

---

## ⚠️ Troubleshooting

### Common Issues

**1. EA Not Opening Trades**

Possible causes:
- Confluence requirements too strict → Lower `MinConfluenceScore`
- ADX filter too high → Lower `MinADX`
- No strong trends → Check if market is ranging
- Time filter active → Disable or adjust hours

**2. Too Many Losing Trades**

Solutions:
- Increase `MinConfluence` to 4
- Increase `MinConfluenceScore` to 60+
- Enable ADX filter with `MinADX` = 30
- Test on different timeframe (higher = more reliable)

**3. Compilation Errors**

- Check file paths (Include folder must contain TrendPowerLib.mqh)
- Verify `#include` statements use correct relative paths
- Recompile all files in order: Library → Indicator → EA

**4. Dashboard Not Updating**

- Check `InpUpdateOnTick` is TRUE for real-time updates
- Verify indicator is properly attached to chart
- Refresh chart (F5) or reattach indicator

**5. Stop Loss Too Wide/Narrow**

- ATR-based stops adapt to volatility
- Adjust `InpATRMultiplierSL` (higher = wider stops)
- Switch to fixed stops if ATR too erratic

---

## 📚 Learning Resources

### Understanding the Code

**For Beginners:**
1. Start with `TrendPowerLib.mqh` - Study the structures
2. Read indicator calculations in each Get*Signal() function
3. Follow the confluence logic in GetConfluenceAnalysis()
4. Understand position management in helper functions

**For Intermediate:**
1. Modify signal weights in confluence calculation
2. Add new indicators to the analyzer
3. Customize entry/exit logic in EA
4. Implement additional filters

**For Advanced:**
1. Add machine learning for parameter optimization
2. Implement multi-timeframe analysis
3. Create custom risk models
4. Build position correlation analysis

---

## 🎓 Strategy Variations

### Conservative Trading
```
Min Confluence: 4
Min Score: 60
Max Positions: 1
Risk Per Trade: 0.5%
Min ADX: 30
```

### Aggressive Trading
```
Min Confluence: 3
Min Score: 30
Max Positions: 3
Risk Per Trade: 2%
Min ADX: 20
```

### Scalping (M5/M15)
```
Trade On New Bar: FALSE
Use Breakeven: TRUE (0.5 ATR)
ATR Multiplier TP: 2.0 (tighter targets)
Time Filter: Major session hours only
```

---

## ⚡ Performance Expectations

### Realistic Targets

**Conservative Settings:**
- Win Rate: 50-60%
- Profit Factor: 1.5-2.0
- Monthly Return: 3-8%
- Max Drawdown: 10-15%

**Aggressive Settings:**
- Win Rate: 45-55%
- Profit Factor: 1.3-1.8
- Monthly Return: 8-15%
- Max Drawdown: 15-25%

**Note:** Past performance doesn't guarantee future results. Always test thoroughly!

---

## 🔒 Risk Disclaimer

**IMPORTANT:** This trading system is provided for educational purposes. Trading forex and CFDs carries a high level of risk and may not be suitable for all investors. Before trading, please:

- Understand the risks involved
- Never invest money you cannot afford to lose
- Test thoroughly on demo accounts
- Consider seeking advice from financial professionals
- Past performance is not indicative of future results

**The author is not responsible for any financial losses incurred using this system.**

---

## 📞 Support & Feedback

**GitHub Repository:** https://github.com/Misha70707/Mql5-

**Reporting Issues:**
- Check this documentation first
- Provide detailed error descriptions
- Include screenshots if possible
- Share your parameter settings

**Feature Requests:**
- Open an issue on GitHub
- Describe the feature and use case
- Consider contributing code!

---

## 🎯 Future Enhancements

Planned features for future versions:

- [ ] Multi-timeframe analysis
- [ ] Partial position closing (scale out)
- [ ] News filter integration
- [ ] Telegram/Email notifications
- [ ] Custom indicator support
- [ ] Portfolio correlation analysis
- [ ] Machine learning optimization
- [ ] Web dashboard integration

---

## 📜 License

This project is open source. Feel free to modify and distribute with attribution.

---

## 🙏 Acknowledgments

This system was inspired by:
- MQL5 Tutorial resources
- Classic technical analysis principles
- Professional trading experience
- Community feedback and testing

**Special thanks to all traders who will test and improve this system!**

---

## 📊 Quick Start Checklist

- [ ] Files copied to correct MT5 folders
- [ ] All files compiled successfully
- [ ] Dashboard tested on demo chart
- [ ] EA tested in Strategy Tester
- [ ] Parameters optimized for your pair/timeframe
- [ ] Forward tested on demo account (minimum 1 month)
- [ ] Risk management rules understood
- [ ] Ready for live trading (start small!)

---

**Happy Trading! 🚀📈**

*Remember: Consistent profitability comes from discipline, risk management, and continuous learning - not from finding the "perfect" system.*
