//+------------------------------------------------------------------+
//|                                                  RiskManager.mqh |
//|                                      MQL5 EA Framework Risk Class |
//|                          Position Sizing & Risk Management Logic |
//+------------------------------------------------------------------+
#property copyright "MQL5 Framework Contributors"
#property link      "https://github.com/mql5-framework"
#property version   "1.00"
#property strict

//+------------------------------------------------------------------+
//| Risk Management Class                                            |
//| Handles position sizing, risk calculations, and drawdown control |
//+------------------------------------------------------------------+
class CRiskManager
  {
private:
   double            m_riskPercentage;         // Risk per trade as % of equity
   double            m_maxDrawdownPercent;     // Maximum allowed drawdown %
   double            m_initialBalance;         // Starting account balance
   bool              m_useFixedLot;            // Flag for fixed lot size mode
   double            m_fixedLot;               // Fixed lot size (if enabled)
   double            m_maxLotSize;             // Maximum allowed lot size
   double            m_minLotSize;             // Minimum allowed lot size
   
   // Private calculation methods
   double            normalizeVolume(double volume);
   double            getAccountEquity(void);
   double            getAccountBalance(void);
   
public:
   // Constructor & Destructor
                     CRiskManager(double riskPercent = 2.0, 
                                  double maxDrawdown = 20.0,
                                  bool useFixed = false,
                                  double fixedLot = 0.1);
                    ~CRiskManager(void);
   
   // Core risk calculation methods
   double            calculateLotSize(string symbol, 
                                      double stopLossPips, 
                                      double riskPercent = 0.0);
   double            calculateLotSizeByPrice(string symbol,
                                             double entryPrice,
                                             double stopLossPrice,
                                             double riskPercent = 0.0);
   
   // Drawdown protection
   bool              isDrawdownExceeded(void);
   double            getCurrentDrawdown(void);
   double            getCurrentDrawdownPercent(void);
   bool              canTrade(void);
   
   // Risk metrics
   double            calculateRiskAmount(double lotSize, 
                                        string symbol,
                                        double stopLossPips);
   double            calculateRiskRewardRatio(double stopLossPips, 
                                             double takeProfitPips);
   double            getMaxPositionSize(string symbol);
   
   // Setters
   void              setRiskPercentage(double percent);
   void              setMaxDrawdown(double percent);
   void              setFixedLot(double lot);
   void              setUseFixedLot(bool useFixed);
   void              resetInitialBalance(void);
   
   // Getters
   double            getRiskPercentage(void) const { return m_riskPercentage; }
   double            getMaxDrawdown(void) const { return m_maxDrawdownPercent; }
   double            getFixedLot(void) const { return m_fixedLot; }
   bool              isUsingFixedLot(void) const { return m_useFixedLot; }
   double            getInitialBalance(void) const { return m_initialBalance; }
  };

//+------------------------------------------------------------------+
//| Constructor                                                       |
//+------------------------------------------------------------------+
CRiskManager::CRiskManager(double riskPercent = 2.0, 
                           double maxDrawdown = 20.0,
                           bool useFixed = false,
                           double fixedLot = 0.1)
   : m_riskPercentage(riskPercent),
     m_maxDrawdownPercent(maxDrawdown),
     m_useFixedLot(useFixed),
     m_fixedLot(fixedLot),
     m_initialBalance(AccountInfoDouble(ACCOUNT_BALANCE))
  {
   // Get account lot limits
   m_minLotSize = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   m_maxLotSize = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   
   // Validate inputs
   if(m_riskPercentage <= 0.0 || m_riskPercentage > 100.0)
     {
      Print("[RiskManager] Warning: Invalid risk percentage. Setting to 2.0%");
      m_riskPercentage = 2.0;
     }
     
   if(m_maxDrawdownPercent <= 0.0 || m_maxDrawdownPercent > 100.0)
     {
      Print("[RiskManager] Warning: Invalid max drawdown. Setting to 20.0%");
      m_maxDrawdownPercent = 20.0;
     }
     
   if(m_fixedLot < m_minLotSize)
     {
      Print("[RiskManager] Warning: Fixed lot below minimum. Adjusting to ", m_minLotSize);
      m_fixedLot = m_minLotSize;
     }
     
   Print("[RiskManager] Initialized - Risk: ", m_riskPercentage, "% | Max DD: ", 
         m_maxDrawdownPercent, "% | Initial Balance: $", m_initialBalance);
  }

//+------------------------------------------------------------------+
//| Destructor                                                        |
//+------------------------------------------------------------------+
CRiskManager::~CRiskManager(void)
  {
   Print("[RiskManager] Destroyed");
  }

//+------------------------------------------------------------------+
//| Calculate Lot Size Based on Risk % and Stop Loss in Pips        |
//+------------------------------------------------------------------+
double CRiskManager::calculateLotSize(string symbol, 
                                      double stopLossPips, 
                                      double riskPercent = 0.0)
  {
   // If fixed lot mode is enabled, return fixed lot
   if(m_useFixedLot)
      return m_fixedLot;
      
   // Use provided risk or default class risk
   double risk = (riskPercent > 0.0) ? riskPercent : m_riskPercentage;
   
   // Calculate risk amount in account currency
   double equity = getAccountEquity();
   double riskAmount = equity * (risk / 100.0);
   
   // Get symbol specifications
   double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   
   // Calculate pip value
   double pipValue;
   if(digits == 3 || digits == 5)
      pipValue = tickValue * 10; // For 5-digit brokers
   else
      pipValue = tickValue;
      
   // Calculate lot size
   double lotSize = 0.0;
   if(stopLossPips > 0 && pipValue > 0)
      lotSize = riskAmount / (stopLossPips * pipValue);
   else
     {
      Print("[RiskManager] Error: Invalid stop loss or pip value");
      return m_minLotSize;
     }
   
   // Normalize and validate lot size
   lotSize = normalizeVolume(lotSize);
   
   Print("[RiskManager] Calculated Lot: ", lotSize, " | Risk: $", 
         NormalizeDouble(riskAmount, 2), " (", risk, "%) | SL: ", stopLossPips, " pips");
   
   return lotSize;
  }

//+------------------------------------------------------------------+
//| Calculate Lot Size Based on Entry and Stop Loss Prices          |
//+------------------------------------------------------------------+
double CRiskManager::calculateLotSizeByPrice(string symbol,
                                             double entryPrice,
                                             double stopLossPrice,
                                             double riskPercent = 0.0)
  {
   // If fixed lot mode is enabled, return fixed lot
   if(m_useFixedLot)
      return m_fixedLot;
      
   // Calculate stop loss distance in pips
   double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   
   double stopLossDistance = MathAbs(entryPrice - stopLossPrice);
   double pipValue = (digits == 3 || digits == 5) ? point * 10 : point;
   double stopLossPips = stopLossDistance / pipValue;
   
   // Use the pip-based calculation
   return calculateLotSize(symbol, stopLossPips, riskPercent);
  }

//+------------------------------------------------------------------+
//| Check if Maximum Drawdown is Exceeded                            |
//+------------------------------------------------------------------+
bool CRiskManager::isDrawdownExceeded(void)
  {
   double currentDD = getCurrentDrawdownPercent();
   
   if(currentDD >= m_maxDrawdownPercent)
     {
      Print("[RiskManager] ALERT: Max drawdown exceeded! Current: ", 
            NormalizeDouble(currentDD, 2), "% | Max: ", m_maxDrawdownPercent, "%");
      return true;
     }
     
   return false;
  }

//+------------------------------------------------------------------+
//| Get Current Drawdown in Account Currency                         |
//+------------------------------------------------------------------+
double CRiskManager::getCurrentDrawdown(void)
  {
   double balance = getAccountBalance();
   double peak = MathMax(m_initialBalance, balance);
   double drawdown = peak - balance;
   
   return MathMax(0.0, drawdown);
  }

//+------------------------------------------------------------------+
//| Get Current Drawdown as Percentage                               |
//+------------------------------------------------------------------+
double CRiskManager::getCurrentDrawdownPercent(void)
  {
   double balance = getAccountBalance();
   double peak = MathMax(m_initialBalance, balance);
   
   if(peak <= 0.0)
      return 0.0;
      
   double drawdownPercent = ((peak - balance) / peak) * 100.0;
   
   return MathMax(0.0, drawdownPercent);
  }

//+------------------------------------------------------------------+
//| Check if Trading is Allowed Based on Risk Rules                  |
//+------------------------------------------------------------------+
bool CRiskManager::canTrade(void)
  {
   // Check drawdown limit
   if(isDrawdownExceeded())
     {
      Print("[RiskManager] Trading disabled: Maximum drawdown reached");
      return false;
     }
     
   // Check if account has sufficient funds
   double equity = getAccountEquity();
   double marginFree = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   
   if(equity <= 0.0 || marginFree <= 0.0)
     {
      Print("[RiskManager] Trading disabled: Insufficient funds");
      return false;
     }
     
   return true;
  }

//+------------------------------------------------------------------+
//| Calculate Risk Amount for Given Position                         |
//+------------------------------------------------------------------+
double CRiskManager::calculateRiskAmount(double lotSize, 
                                         string symbol,
                                         double stopLossPips)
  {
   double tickValue = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   
   double pipValue = (digits == 3 || digits == 5) ? tickValue * 10 : tickValue;
   double riskAmount = lotSize * stopLossPips * pipValue;
   
   return riskAmount;
  }

//+------------------------------------------------------------------+
//| Calculate Risk-Reward Ratio                                      |
//+------------------------------------------------------------------+
double CRiskManager::calculateRiskRewardRatio(double stopLossPips, 
                                              double takeProfitPips)
  {
   if(stopLossPips <= 0.0)
      return 0.0;
      
   return takeProfitPips / stopLossPips;
  }

//+------------------------------------------------------------------+
//| Get Maximum Position Size Based on Margin                        |
//+------------------------------------------------------------------+
double CRiskManager::getMaxPositionSize(string symbol)
  {
   double marginFree = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   double marginRequired = SymbolInfoDouble(symbol, SYMBOL_MARGIN_INITIAL);
   
   if(marginRequired <= 0.0)
      return m_minLotSize;
      
   double maxLot = (marginFree / marginRequired) * 0.8; // Use 80% of available margin
   
   return normalizeVolume(maxLot);
  }

//+------------------------------------------------------------------+
//| Normalize Volume to Broker Requirements                          |
//+------------------------------------------------------------------+
double CRiskManager::normalizeVolume(double volume)
  {
   double volumeStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   
   // Normalize to step
   volume = MathFloor(volume / volumeStep) * volumeStep;
   
   // Apply limits
   if(volume < m_minLotSize)
      volume = m_minLotSize;
   if(volume > m_maxLotSize)
      volume = m_maxLotSize;
      
   return NormalizeDouble(volume, 2);
  }

//+------------------------------------------------------------------+
//| Get Account Equity                                               |
//+------------------------------------------------------------------+
double CRiskManager::getAccountEquity(void)
  {
   return AccountInfoDouble(ACCOUNT_EQUITY);
  }

//+------------------------------------------------------------------+
//| Get Account Balance                                              |
//+------------------------------------------------------------------+
double CRiskManager::getAccountBalance(void)
  {
   return AccountInfoDouble(ACCOUNT_BALANCE);
  }

//+------------------------------------------------------------------+
//| Setters                                                           |
//+------------------------------------------------------------------+
void CRiskManager::setRiskPercentage(double percent)
  {
   if(percent > 0.0 && percent <= 100.0)
     {
      m_riskPercentage = percent;
      Print("[RiskManager] Risk percentage updated to: ", percent, "%");
     }
  }

void CRiskManager::setMaxDrawdown(double percent)
  {
   if(percent > 0.0 && percent <= 100.0)
     {
      m_maxDrawdownPercent = percent;
      Print("[RiskManager] Max drawdown updated to: ", percent, "%");
     }
  }

void CRiskManager::setFixedLot(double lot)
  {
   if(lot >= m_minLotSize)
     {
      m_fixedLot = normalizeVolume(lot);
      Print("[RiskManager] Fixed lot updated to: ", m_fixedLot);
     }
  }

void CRiskManager::setUseFixedLot(bool useFixed)
  {
   m_useFixedLot = useFixed;
   Print("[RiskManager] Fixed lot mode: ", useFixed ? "ENABLED" : "DISABLED");
  }

void CRiskManager::resetInitialBalance(void)
  {
   m_initialBalance = AccountInfoDouble(ACCOUNT_BALANCE);
   Print("[RiskManager] Initial balance reset to: $", m_initialBalance);
  }
//+------------------------------------------------------------------+
