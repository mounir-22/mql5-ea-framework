//+------------------------------------------------------------------+
//|                                                       MyEA.mq5   |
//|                                Professional MQL5 Expert Advisor   |
//|                              Modular OOP Trading Framework Demo  |
//+------------------------------------------------------------------+
#property copyright "MQL5 Framework Contributors"
#property link      "https://github.com/mql5-framework"
#property version   "1.00"
#property strict

// Include framework components
#include <MyEAFramework/Base/StrategyBase.mqh>
#include <MyEAFramework/Trade/TradeManager.mqh>
#include <MyEAFramework/Risk/RiskManager.mqh>
#include <MyEAFramework/Signals/SignalProvider.mqh>
#include <MyEAFramework/Utils/ErrorHandler.mqh>

//--- Input parameters
input group "===== Strategy Settings ====="
input int                InpMagicNumber = 123456;          // Magic Number
input string             InpTradeComment = "MyEA v1.0";     // Trade Comment

input group "===== Risk Management ====="
input double             InpRiskPercent = 2.0;              // Risk Per Trade (%)
input double             InpMaxDrawdown = 20.0;             // Max Drawdown (%)
input bool               InpUseFixedLot = false;            // Use Fixed Lot Size
input double             InpFixedLot = 0.1;                 // Fixed Lot Size

input group "===== Trade Management ====="
input double             InpStopLossPips = 50.0;            // Stop Loss (pips)
input double             InpTakeProfitPips = 100.0;         // Take Profit (pips)
input double             InpBreakEvenTrigger = 30.0;        // Break-Even Trigger (pips)
input double             InpBreakEvenOffset = 5.0;          // Break-Even Offset (pips)
input double             InpTrailingStart = 40.0;           // Trailing Stop Start (pips)
input double             InpTrailingStep = 5.0;             // Trailing Stop Step (pips)
input double             InpTrailingDistance = 20.0;        // Trailing Distance (pips)

input group "===== Signal Parameters ====="
input int                InpRsiPeriod = 14;                 // RSI Period
input double             InpRsiOverbought = 70.0;           // RSI Overbought Level
input double             InpRsiOversold = 30.0;             // RSI Oversold Level
input int                InpMaFastPeriod = 10;              // Fast MA Period
input int                InpMaSlowPeriod = 20;              // Slow MA Period
input ENUM_MA_METHOD     InpMaMethod = MODE_EMA;            // MA Method
input ENUM_TIMEFRAMES    InpSignalTimeframe = PERIOD_H1;    // Signal Timeframe

input group "===== System Settings ====="
input bool               InpVerboseLogging = true;          // Verbose Logging
input int                InpMaxPositions = 1;               // Max Concurrent Positions

//--- Global objects
CTradeManager*           g_tradeManager = NULL;
CRiskManager*            g_riskManager = NULL;
CRsiMaSignalProvider*    g_signalProvider = NULL;
CErrorHandler*           g_errorHandler = NULL;

//--- Global variables
datetime                 g_lastBarTime = 0;
bool                     g_isInitialized = false;

//+------------------------------------------------------------------+
//| Expert initialization function                                    |
//+------------------------------------------------------------------+
int OnInit()
  {
   Print("========================================");
   Print("  MyEA Expert Advisor Initializing...");
   Print("========================================");
   
   // Initialize Error Handler first
   g_errorHandler = new CErrorHandler("MyEA", InpVerboseLogging);
   if(g_errorHandler == NULL)
     {
      Print("CRITICAL ERROR: Failed to create Error Handler");
      return INIT_FAILED;
     }
   
   // Initialize Risk Manager
   g_riskManager = new CRiskManager(InpRiskPercent, InpMaxDrawdown, 
                                    InpUseFixedLot, InpFixedLot);
   if(g_riskManager == NULL)
     {
      g_errorHandler.logError("Failed to create Risk Manager");
      return INIT_FAILED;
     }
   
   // Check if trading is allowed
   if(!g_riskManager.canTrade())
     {
      g_errorHandler.logWarning("Trading conditions not met. Check drawdown limits.");
     }
   
   // Initialize Trade Manager
   g_tradeManager = new CTradeManager(InpMagicNumber, _Symbol, 10);
   if(g_tradeManager == NULL)
     {
      g_errorHandler.logError("Failed to create Trade Manager");
      return INIT_FAILED;
     }
   
   // Configure trade management parameters
   g_tradeManager.setBreakEvenParameters(InpBreakEvenTrigger, InpBreakEvenOffset);
   g_tradeManager.setTrailingParameters(InpTrailingStart, InpTrailingStep, InpTrailingDistance);
   
   // Initialize Signal Provider
   g_signalProvider = new CRsiMaSignalProvider(_Symbol, InpSignalTimeframe, 
                                               InpRsiPeriod, InpMaFastPeriod, 
                                               InpMaSlowPeriod);
   if(g_signalProvider == NULL)
     {
      g_errorHandler.logError("Failed to create Signal Provider");
      return INIT_FAILED;
     }
   
   // Configure signal parameters
   g_signalProvider.setRsiParameters(InpRsiPeriod, InpRsiOverbought, InpRsiOversold);
   g_signalProvider.setMaParameters(InpMaFastPeriod, InpMaSlowPeriod, InpMaMethod);
   
   // Initialize signal provider indicators
   if(!g_signalProvider.init())
     {
      g_errorHandler.logError("Failed to initialize Signal Provider indicators");
      return INIT_FAILED;
     }
   
   // Validate chart settings
   if(_Period != InpSignalTimeframe)
     {
      g_errorHandler.logWarning("Chart timeframe differs from signal timeframe. Signals use " + 
                                EnumToString(InpSignalTimeframe));
     }
   
   // Check auto-trading permission
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
     {
      g_errorHandler.logError("Auto-trading is disabled in the terminal");
      return INIT_FAILED;
     }
   
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED))
     {
      g_errorHandler.logError("Auto-trading is disabled for this EA. Check permissions.");
      return INIT_FAILED;
     }
   
   // Print initialization summary
   Print("========================================");
   Print("  Initialization Successful!");
   Print("  Magic Number: ", InpMagicNumber);
   Print("  Symbol: ", _Symbol);
   Print("  Risk per Trade: ", InpRiskPercent, "%");
   Print("  Stop Loss: ", InpStopLossPips, " pips");
   Print("  Take Profit: ", InpTakeProfitPips, " pips");
   Print("  Signal Timeframe: ", EnumToString(InpSignalTimeframe));
   Print("  RSI Period: ", InpRsiPeriod);
   Print("  MA Fast/Slow: ", InpMaFastPeriod, "/", InpMaSlowPeriod);
   Print("========================================");
   
   g_isInitialized = true;
   g_lastBarTime = iTime(_Symbol, InpSignalTimeframe, 0);
   
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   Print("========================================");
   Print("  MyEA Expert Advisor Shutting Down...");
   Print("  Reason: ", getUninitReasonText(reason));
   Print("========================================");
   
   // Clean up objects
   if(g_signalProvider != NULL)
     {
      delete g_signalProvider;
      g_signalProvider = NULL;
     }
   
   if(g_tradeManager != NULL)
     {
      delete g_tradeManager;
      g_tradeManager = NULL;
     }
   
   if(g_riskManager != NULL)
     {
      delete g_riskManager;
      g_riskManager = NULL;
     }
   
   if(g_errorHandler != NULL)
     {
      delete g_errorHandler;
      g_errorHandler = NULL;
     }
   
   Print("========================================");
   Print("  Cleanup Complete. Goodbye!");
   Print("========================================");
  }

//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick()
  {
   // Check if EA is properly initialized
   if(!g_isInitialized)
      return;
   
   // Check for new bar on signal timeframe
   datetime currentBarTime = iTime(_Symbol, InpSignalTimeframe, 0);
   if(currentBarTime == g_lastBarTime)
      return; // Not a new bar, wait
   
   g_lastBarTime = currentBarTime;
   
   // Update trade management (break-even and trailing stop)
   g_tradeManager.manageBreakEven();
   g_tradeManager.manageTrailingStop();
   
   // Check if we can trade
   if(!g_riskManager.canTrade())
     {
      g_errorHandler.logWarning("Trading disabled due to risk management rules");
      return;
     }
   
   // Check position limits
   int currentPositions = g_tradeManager.getPositionsByMagic();
   if(currentPositions >= InpMaxPositions)
     {
      g_errorHandler.logDebug("Max positions reached. Current: " + IntegerToString(currentPositions));
      return;
     }
   
   // Get trading signal
   ENUM_SIGNAL_TYPE signal = g_signalProvider.getSignal();
   
   // Process signals
   if(signal == SIGNAL_BUY)
     {
      executeBuySignal();
     }
   else if(signal == SIGNAL_SELL)
     {
      executeSellSignal();
     }
  }

//+------------------------------------------------------------------+
//| Execute Buy Signal                                                |
//+------------------------------------------------------------------+
void executeBuySignal()
  {
   g_errorHandler.logInfo("Processing BUY signal...");
   
   // Get current prices
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double pipValue = (digits == 3 || digits == 5) ? point * 10 : point;
   
   // Calculate stop loss and take profit
   double stopLoss = ask - (InpStopLossPips * pipValue);
   double takeProfit = ask + (InpTakeProfitPips * pipValue);
   
   // Calculate lot size
   double lotSize = g_riskManager.calculateLotSize(_Symbol, InpStopLossPips);
   
   // Open buy position
   bool result = g_tradeManager.openBuy(lotSize, stopLoss, takeProfit, InpTradeComment);
   
   if(result)
     {
      g_errorHandler.logInfo("BUY order executed successfully");
     }
   else
     {
      uint retcode = g_tradeManager.getLastReturnCode();
      g_errorHandler.logTradeError(retcode, "BUY");
     }
  }

//+------------------------------------------------------------------+
//| Execute Sell Signal                                               |
//+------------------------------------------------------------------+
void executeSellSignal()
  {
   g_errorHandler.logInfo("Processing SELL signal...");
   
   // Get current prices
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   double pipValue = (digits == 3 || digits == 5) ? point * 10 : point;
   
   // Calculate stop loss and take profit
   double stopLoss = bid + (InpStopLossPips * pipValue);
   double takeProfit = bid - (InpTakeProfitPips * pipValue);
   
   // Calculate lot size
   double lotSize = g_riskManager.calculateLotSize(_Symbol, InpStopLossPips);
   
   // Open sell position
   bool result = g_tradeManager.openSell(lotSize, stopLoss, takeProfit, InpTradeComment);
   
   if(result)
     {
      g_errorHandler.logInfo("SELL order executed successfully");
     }
   else
     {
      uint retcode = g_tradeManager.getLastReturnCode();
      g_errorHandler.logTradeError(retcode, "SELL");
     }
  }

//+------------------------------------------------------------------+
//| Trade event handler                                               |
//+------------------------------------------------------------------+
void OnTrade()
  {
   // This function is called when trade event occurs
   // You can add custom logic here if needed
   g_errorHandler.logDebug("Trade event detected");
  }

//+------------------------------------------------------------------+
//| Get human-readable uninitialization reason                        |
//+------------------------------------------------------------------+
string getUninitReasonText(int reason)
  {
   switch(reason)
     {
      case REASON_PROGRAM:     return "EA stopped by user";
      case REASON_REMOVE:      return "EA removed from chart";
      case REASON_RECOMPILE:   return "EA recompiled";
      case REASON_CHARTCHANGE: return "Chart symbol or period changed";
      case REASON_CHARTCLOSE:  return "Chart closed";
      case REASON_PARAMETERS:  return "Input parameters changed";
      case REASON_ACCOUNT:     return "Account changed";
      case REASON_TEMPLATE:    return "Template applied";
      case REASON_INITFAILED:  return "Initialization failed";
      case REASON_CLOSE:       return "Terminal closed";
      default:                 return "Unknown reason: " + IntegerToString(reason);
     }
  }
//+------------------------------------------------------------------+
