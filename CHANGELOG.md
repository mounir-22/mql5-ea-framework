# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-12-17

### Added
- Initial release of MQL5 EA Framework
- CStrategyBase abstract class for strategy implementations
- CTradeManager class with comprehensive trade execution features
  - Break-even functionality
  - Trailing stop management
  - Position monitoring and statistics
- CRiskManager class for position sizing and risk control
  - Dynamic lot calculation based on equity and risk percentage
  - Maximum drawdown protection
  - Fixed lot mode support
- CSignalProvider interface with RSI + MA implementation
  - Configurable indicator parameters
  - Modular signal generation
- CErrorHandler for comprehensive error logging
  - Human-readable trade return code descriptions
  - Categorized logging levels
- Complete example EA (MyEA.mq5)
- Test EA for TradeManager validation
- Comprehensive documentation

### Architecture
- Object-oriented design with dependency injection
- Modular component structure
- MQL5 Standard Library integration
- Strict type checking enabled

### Documentation
- Complete README with installation and usage guide
- Project overview with component details
- Contributing guidelines
- MIT License

## [Unreleased]

### Planned Features
- Multi-timeframe signal analysis
- Advanced trailing stop algorithms
- Position scaling (martingale/anti-martingale)
- News filter integration
- Telegram notifications
- Web dashboard for monitoring
- Additional signal providers (MACD, Bollinger Bands, etc.)

---

[1.0.0]: https://github.com/yourusername/mql5-ea-framework/releases/tag/v1.0.0
