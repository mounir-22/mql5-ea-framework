# MQL5 Expert Advisor Framework

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![MQL5](https://img.shields.io/badge/MQL5-Framework-blue.svg)](https://www.mql5.com)
[![Version](https://img.shields.io/badge/version-1.0.0-green.svg)](https://github.com/mql5-framework/releases)

A professional, modular MQL5 Expert Advisor framework built with Object-Oriented Programming (OOP) principles. Designed for algorithmic traders who value clean architecture, maintainability, and extensibility.

## 📁 Project Structure

```
Trading/
├── Experts/
│   └── MyEA.mq5                      # Main Expert Advisor
├── Include/
│   └── MyEAFramework/
│       ├── Base/
│       │   └── StrategyBase.mqh      # Abstract strategy base class
│       ├── Trade/
│       │   └── TradeManager.mqh      # Trade execution & management
│       ├── Risk/
│       │   └── RiskManager.mqh       # Position sizing & risk control
│       ├── Signals/
│       │   └── SignalProvider.mqh    # Signal generation (RSI + MA)
│       └── Utils/
│           └── ErrorHandler.mqh      # Error logging & handling
└── Scripts/
    └── HelloWorld.mq5                # Test script
```

## 🎯 Features

### Core Components

1. **CStrategyBase** - Abstract base class for trading strategies
   - Virtual methods for lifecycle management (OnInit, OnDeinit, OnTick, OnTrade)
   - Extensible design for custom strategy implementations

2. **CTradeManager** - Trade execution and position management
   - Wraps MQL5 Standard Library CTrade class
   - Break-Even functionality (configurable trigger and offset)
   - Trailing Stop (configurable start, step, and distance)
   - Position monitoring and modification
   - Detailed trade logging

3. **CRiskManager** - Position sizing and risk control
   - Dynamic lot calculation based on account equity and risk percentage
   - Stop loss distance-based position sizing
   - Maximum drawdown protection
   - Fixed lot mode support
   - Risk-reward ratio calculations

4. **CSignalProvider** - Market analysis and signal generation
   - Modular signal interface for easy strategy swapping
   - RSI + Moving Average crossover implementation
   - Configurable indicator parameters
   - Signal filtering based on RSI overbought/oversold levels

5. **CErrorHandler** - Comprehensive error management
   - Human-readable trade error descriptions
   - Categorized logging (Error, Warning, Info, Debug)
   - Trade retry suggestions
   - Verbose logging mode

## ⚙️ Configuration

### Risk Management Parameters
- **Risk Per Trade**: 2% (default)
- **Max Drawdown**: 20% (default)
- **Fixed Lot Mode**: Optional

### Trade Management Parameters
- **Stop Loss**: 50 pips (default)
- **Take Profit**: 100 pips (default)
- **Break-Even Trigger**: 30 pips (default)
- **Trailing Stop Start**: 40 pips (default)

### Signal Parameters
- **RSI Period**: 14 (default)
- **RSI Overbought**: 70 (default)
- **RSI Oversold**: 30 (default)
- **Fast MA Period**: 10 (default)
- **Slow MA Period**: 20 (default)

## 🚀 Getting Started

### Prerequisites
- MetaTrader 5 Terminal
- MQL5 MetaEditor (included with MT5)
- Visual Studio Code (optional, for editing)

### Installation

1. **Copy Framework Files**
   ```
   Copy the entire 'Include/MyEAFramework/' folder to your MT5 data directory:
   C:\Users\<Username>\AppData\Roaming\MetaQuotes\Terminal\<TerminalID>\MQL5\Include\
   ```

2. **Copy Expert Advisor**
   ```
   Copy 'Experts/MyEA.mq5' to:
   C:\Users\<Username>\AppData\Roaming\MetaQuotes\Terminal\<TerminalID>\MQL5\Experts\
   ```

### Compilation

1. Open MetaEditor (F4 in MT5 or from Tools menu)
2. Open `MyEA.mq5` file
3. Press F7 to compile
4. Check for any errors in the Errors tab

### Running the EA

1. Open MetaTrader 5
2. Open a chart for your desired symbol
3. Navigate to Navigator → Expert Advisors
4. Drag `MyEA` onto the chart
5. Configure input parameters
6. Enable Auto-Trading (Ctrl+E or toolbar button)
7. Click OK to start the EA

## 📊 Usage Example

The EA automatically:
1. Monitors the market for RSI + MA crossover signals
2. Calculates appropriate position size based on risk parameters
3. Opens positions with predefined stop loss and take profit
4. Manages positions with break-even and trailing stop
5. Logs all activities to the Journal

## 🔧 Customization

### Creating Custom Signal Providers

Inherit from `CSignalProvider` and implement:
```cpp
class CMyCustomSignal : public CSignalProvider
{
public:
   virtual bool init(void);
   virtual void deinit(void);
   virtual ENUM_SIGNAL_TYPE getSignal(void);
};
```

### Extending Strategy Base

Create custom strategies by inheriting from `CStrategyBase`:
```cpp
class CMyStrategy : public CStrategyBase
{
public:
   virtual int onInit(void);
   virtual void onDeinit(const int reason);
   virtual void onTick(void);
   virtual void onTrade(void);
};
```

## 📝 Coding Standards

- **Strict Mode**: All files use `#property strict`
- **Naming Conventions**:
  - Classes: PascalCase (e.g., `CTradeManager`)
  - Methods: camelCase (e.g., `calculateLotSize`)
  - Member variables: m_ prefix (e.g., `m_riskPercentage`)
- **Dependency Injection**: No global variables in classes
- **MQL5 Standard Library**: Used where appropriate

## ⚠️ Risk Warning

Trading foreign exchange and other financial instruments carries a high level of risk. This EA is provided for educational purposes. Always test thoroughly on a demo account before using real funds.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for details on our code of conduct and the process for submitting pull requests.

### Contributors

- **Issues**: [GitHub Issues](https://github.com/mql5-framework/issues)
- **Discussions**: [GitHub Discussions](https://github.com/mql5-framework/discussions)
- **MQL5 Reference**: [Official Documentation](https://www.mql5.com/en/docs)
- **MQL5 Forum**: [Communityupport

For issues or questions, refer to the MQL5 documentation:
- [MQL5 Reference](https://www.mql5.com/en/docs)
- [MQL5 Forum](https://www.mql5.com/en/forum)

## 🔄 Version History
See [CHANGELOG.md](CHANGELOG.md) for a complete version history.

## 🌟 Star History

If you find this project useful, please consider giving it a star ⭐ on GitHub!

## 📊 Project Status

- ✅ Core framework: Stable
- ✅ Documentation: Complete
- 🚧 Advanced features: In development
- 🚧 Additional signal providers: Planned

---

**Happy Trading! 📈**

*Disclaimer: This software is for educational purposes only. Use at your own risk. Past performance does not guarantee future results. Always test thoroughly on demo accounts before live trading.
**Happy Trading! 📈**
