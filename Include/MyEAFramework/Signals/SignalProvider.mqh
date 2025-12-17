//+------------------------------------------------------------------+
//|                                               SignalProvider.mqh |
//|                                    MQL5 EA Framework Signal Class |
//|                              Market Analysis & Signal Generation  |
//+------------------------------------------------------------------+
#property copyright "MQL5 Framework Contributors"
#property link      "https://github.com/mql5-framework"
#property version   "1.00"
#property strict

// Signal types enumeration
enum ENUM_SIGNAL_TYPE
  {
   SIGNAL_NONE = 0,      // No signal
   SIGNAL_BUY = 1,       // Buy signal
   SIGNAL_SELL = -1      // Sell signal
  };

//+------------------------------------------------------------------+
//| Signal Provider Base Class (Interface)                           |
//| Abstract class that defines signal generation interface          |
//+------------------------------------------------------------------+
class CSignalProvider
  {
protected:
   string            m_symbol;                 // Trading symbol
   ENUM_TIMEFRAMES   m_timeframe;             // Analysis timeframe
   bool              m_isInitialized;         // Initialization flag
   
   // Constructor protection
   CSignalProvider(string symbol, ENUM_TIMEFRAMES timeframe);
   
public:
   // Destructor
   virtual ~CSignalProvider(void);
   
   // Pure virtual methods - must be implemented by derived classes
   virtual bool      init(void) = 0;
   virtual void      deinit(void) = 0;
   virtual ENUM_SIGNAL_TYPE getSignal(void) = 0;
   
   // Common methods
   bool              isInitialized(void) const { return m_isInitialized; }
   string            getSymbol(void) const { return m_symbol; }
   ENUM_TIMEFRAMES   getTimeframe(void) const { return m_timeframe; }
  };

//+------------------------------------------------------------------+
//| RSI + Moving Average Signal Provider                             |
//| Implements simple RSI + MA crossover strategy                    |
//+------------------------------------------------------------------+
class CRsiMaSignalProvider : public CSignalProvider
  {
private:
   // Indicator handles
   int               m_rsiHandle;             // RSI indicator handle
   int               m_maFastHandle;          // Fast MA handle
   int               m_maSlowHandle;          // Slow MA handle
   
   // Indicator parameters
   int               m_rsiPeriod;             // RSI period
   ENUM_APPLIED_PRICE m_rsiAppliedPrice;     // RSI applied price
   int               m_maFastPeriod;          // Fast MA period
   int               m_maSlowPeriod;          // Slow MA period
   ENUM_MA_METHOD    m_maMethod;              // MA method
   ENUM_APPLIED_PRICE m_maAppliedPrice;      // MA applied price
   
   // Signal thresholds
   double            m_rsiOverbought;         // RSI overbought level
   double            m_rsiOversold;           // RSI oversold level
   
   // Indicator buffers
   double            m_rsiBuffer[];           // RSI values
   double            m_maFastBuffer[];        // Fast MA values
   double            m_maSlowBuffer[];        // Slow MA values
   
   // Private methods
   bool              updateIndicators(void);
   bool              checkMaCrossover(void);
   bool              checkRsiCondition(ENUM_SIGNAL_TYPE signalType);
   
public:
   // Constructor
   CRsiMaSignalProvider(string symbol, 
                        ENUM_TIMEFRAMES timeframe,
                        int rsiPeriod = 14,
                        int maFastPeriod = 10,
                        int maSlowPeriod = 20);
   
   // Destructor
   ~CRsiMaSignalProvider(void);
   
   // Implementation of interface methods
   virtual bool      init(void);
   virtual void      deinit(void);
   virtual ENUM_SIGNAL_TYPE getSignal(void);
   
   // Configuration methods
   void              setRsiParameters(int period, double overbought, double oversold);
   void              setMaParameters(int fastPeriod, int slowPeriod, ENUM_MA_METHOD method);
   
   // Indicator value getters
   double            getRsiValue(int shift = 0);
   double            getFastMaValue(int shift = 0);
   double            getSlowMaValue(int shift = 0);
  };

//+------------------------------------------------------------------+
//| CSignalProvider Base Constructor                                 |
//+------------------------------------------------------------------+
CSignalProvider::CSignalProvider(string symbol, ENUM_TIMEFRAMES timeframe)
   : m_symbol(symbol),
     m_timeframe(timeframe),
     m_isInitialized(false)
  {
   if(m_symbol == "" || m_symbol == NULL)
      m_symbol = _Symbol;
      
   if(m_timeframe == PERIOD_CURRENT)
      m_timeframe = _Period;
  }

//+------------------------------------------------------------------+
//| CSignalProvider Base Destructor                                  |
//+------------------------------------------------------------------+
CSignalProvider::~CSignalProvider(void)
  {
   Print("[SignalProvider] Base destructor called");
  }

//+------------------------------------------------------------------+
//| CRsiMaSignalProvider Constructor                                 |
//+------------------------------------------------------------------+
CRsiMaSignalProvider::CRsiMaSignalProvider(string symbol, 
                                           ENUM_TIMEFRAMES timeframe,
                                           int rsiPeriod = 14,
                                           int maFastPeriod = 10,
                                           int maSlowPeriod = 20)
   : CSignalProvider(symbol, timeframe),
     m_rsiPeriod(rsiPeriod),
     m_maFastPeriod(maFastPeriod),
     m_maSlowPeriod(maSlowPeriod),
     m_rsiAppliedPrice(PRICE_CLOSE),
     m_maMethod(MODE_EMA),
     m_maAppliedPrice(PRICE_CLOSE),
     m_rsiOverbought(70.0),
     m_rsiOversold(30.0),
     m_rsiHandle(INVALID_HANDLE),
     m_maFastHandle(INVALID_HANDLE),
     m_maSlowHandle(INVALID_HANDLE)
  {
   ArraySetAsSeries(m_rsiBuffer, true);
   ArraySetAsSeries(m_maFastBuffer, true);
   ArraySetAsSeries(m_maSlowBuffer, true);
   
   Print("[RSI+MA Signal] Constructor initialized - RSI:", m_rsiPeriod, 
         " | Fast MA:", m_maFastPeriod, " | Slow MA:", m_maSlowPeriod);
  }

//+------------------------------------------------------------------+
//| CRsiMaSignalProvider Destructor                                  |
//+------------------------------------------------------------------+
CRsiMaSignalProvider::~CRsiMaSignalProvider(void)
  {
   deinit();
  }

//+------------------------------------------------------------------+
//| Initialize Indicators                                            |
//+------------------------------------------------------------------+
bool CRsiMaSignalProvider::init(void)
  {
   // Create RSI indicator
   m_rsiHandle = iRSI(m_symbol, m_timeframe, m_rsiPeriod, m_rsiAppliedPrice);
   if(m_rsiHandle == INVALID_HANDLE)
     {
      Print("[RSI+MA Signal] ERROR: Failed to create RSI indicator");
      return false;
     }
   
   // Create Fast MA indicator
   m_maFastHandle = iMA(m_symbol, m_timeframe, m_maFastPeriod, 0, m_maMethod, m_maAppliedPrice);
   if(m_maFastHandle == INVALID_HANDLE)
     {
      Print("[RSI+MA Signal] ERROR: Failed to create Fast MA indicator");
      IndicatorRelease(m_rsiHandle);
      return false;
     }
   
   // Create Slow MA indicator
   m_maSlowHandle = iMA(m_symbol, m_timeframe, m_maSlowPeriod, 0, m_maMethod, m_maAppliedPrice);
   if(m_maSlowHandle == INVALID_HANDLE)
     {
      Print("[RSI+MA Signal] ERROR: Failed to create Slow MA indicator");
      IndicatorRelease(m_rsiHandle);
      IndicatorRelease(m_maFastHandle);
      return false;
     }
   
   // Wait for indicators to calculate
   Sleep(100);
   
   m_isInitialized = true;
   Print("[RSI+MA Signal] Initialized successfully");
   
   return true;
  }

//+------------------------------------------------------------------+
//| Release Indicator Handles                                        |
//+------------------------------------------------------------------+
void CRsiMaSignalProvider::deinit(void)
  {
   if(m_rsiHandle != INVALID_HANDLE)
     {
      IndicatorRelease(m_rsiHandle);
      m_rsiHandle = INVALID_HANDLE;
     }
     
   if(m_maFastHandle != INVALID_HANDLE)
     {
      IndicatorRelease(m_maFastHandle);
      m_maFastHandle = INVALID_HANDLE;
     }
     
   if(m_maSlowHandle != INVALID_HANDLE)
     {
      IndicatorRelease(m_maSlowHandle);
      m_maSlowHandle = INVALID_HANDLE;
     }
   
   m_isInitialized = false;
   Print("[RSI+MA Signal] Deinitialized");
  }

//+------------------------------------------------------------------+
//| Get Trading Signal                                               |
//+------------------------------------------------------------------+
ENUM_SIGNAL_TYPE CRsiMaSignalProvider::getSignal(void)
  {
   if(!m_isInitialized)
     {
      Print("[RSI+MA Signal] ERROR: Not initialized");
      return SIGNAL_NONE;
     }
   
   // Update indicator values
   if(!updateIndicators())
      return SIGNAL_NONE;
   
   // Check for buy signal: Fast MA crosses above Slow MA + RSI not overbought
   if(checkMaCrossover() && checkRsiCondition(SIGNAL_BUY))
     {
      Print("[RSI+MA Signal] BUY signal generated | RSI:", 
            NormalizeDouble(m_rsiBuffer[0], 2),
            " | Fast MA:", NormalizeDouble(m_maFastBuffer[0], 5),
            " | Slow MA:", NormalizeDouble(m_maSlowBuffer[0], 5));
      return SIGNAL_BUY;
     }
   
   // Check for sell signal: Fast MA crosses below Slow MA + RSI not oversold
   if(!checkMaCrossover() && m_maFastBuffer[1] > m_maSlowBuffer[1] && 
      m_maFastBuffer[0] < m_maSlowBuffer[0] && checkRsiCondition(SIGNAL_SELL))
     {
      Print("[RSI+MA Signal] SELL signal generated | RSI:", 
            NormalizeDouble(m_rsiBuffer[0], 2),
            " | Fast MA:", NormalizeDouble(m_maFastBuffer[0], 5),
            " | Slow MA:", NormalizeDouble(m_maSlowBuffer[0], 5));
      return SIGNAL_SELL;
     }
   
   return SIGNAL_NONE;
  }

//+------------------------------------------------------------------+
//| Update Indicator Buffers                                         |
//+------------------------------------------------------------------+
bool CRsiMaSignalProvider::updateIndicators(void)
  {
   // Copy RSI values
   if(CopyBuffer(m_rsiHandle, 0, 0, 3, m_rsiBuffer) <= 0)
     {
      Print("[RSI+MA Signal] ERROR: Failed to copy RSI buffer");
      return false;
     }
   
   // Copy Fast MA values
   if(CopyBuffer(m_maFastHandle, 0, 0, 3, m_maFastBuffer) <= 0)
     {
      Print("[RSI+MA Signal] ERROR: Failed to copy Fast MA buffer");
      return false;
     }
   
   // Copy Slow MA values
   if(CopyBuffer(m_maSlowHandle, 0, 0, 3, m_maSlowBuffer) <= 0)
     {
      Print("[RSI+MA Signal] ERROR: Failed to copy Slow MA buffer");
      return false;
     }
   
   return true;
  }

//+------------------------------------------------------------------+
//| Check for MA Crossover (Fast crosses above Slow)                 |
//+------------------------------------------------------------------+
bool CRsiMaSignalProvider::checkMaCrossover(void)
  {
   // Fast MA crosses above Slow MA
   return (m_maFastBuffer[1] < m_maSlowBuffer[1] && m_maFastBuffer[0] > m_maSlowBuffer[0]);
  }

//+------------------------------------------------------------------+
//| Check RSI Condition for Signal Type                              |
//+------------------------------------------------------------------+
bool CRsiMaSignalProvider::checkRsiCondition(ENUM_SIGNAL_TYPE signalType)
  {
   if(signalType == SIGNAL_BUY)
     {
      // For buy: RSI should not be overbought and preferably coming from oversold
      return (m_rsiBuffer[0] < m_rsiOverbought);
     }
   else if(signalType == SIGNAL_SELL)
     {
      // For sell: RSI should not be oversold and preferably coming from overbought
      return (m_rsiBuffer[0] > m_rsiOversold);
     }
   
   return false;
  }

//+------------------------------------------------------------------+
//| Set RSI Parameters                                               |
//+------------------------------------------------------------------+
void CRsiMaSignalProvider::setRsiParameters(int period, double overbought, double oversold)
  {
   m_rsiPeriod = period;
   m_rsiOverbought = overbought;
   m_rsiOversold = oversold;
   
   Print("[RSI+MA Signal] RSI parameters updated: Period=", period, 
         " | OB=", overbought, " | OS=", oversold);
  }

//+------------------------------------------------------------------+
//| Set MA Parameters                                                |
//+------------------------------------------------------------------+
void CRsiMaSignalProvider::setMaParameters(int fastPeriod, int slowPeriod, ENUM_MA_METHOD method)
  {
   m_maFastPeriod = fastPeriod;
   m_maSlowPeriod = slowPeriod;
   m_maMethod = method;
   
   Print("[RSI+MA Signal] MA parameters updated: Fast=", fastPeriod, 
         " | Slow=", slowPeriod);
  }

//+------------------------------------------------------------------+
//| Get Current RSI Value                                            |
//+------------------------------------------------------------------+
double CRsiMaSignalProvider::getRsiValue(int shift = 0)
  {
   if(shift < 0 || shift >= ArraySize(m_rsiBuffer))
      return 0.0;
   
   return m_rsiBuffer[shift];
  }

//+------------------------------------------------------------------+
//| Get Current Fast MA Value                                        |
//+------------------------------------------------------------------+
double CRsiMaSignalProvider::getFastMaValue(int shift = 0)
  {
   if(shift < 0 || shift >= ArraySize(m_maFastBuffer))
      return 0.0;
   
   return m_maFastBuffer[shift];
  }

//+------------------------------------------------------------------+
//| Get Current Slow MA Value                                        |
//+------------------------------------------------------------------+
double CRsiMaSignalProvider::getSlowMaValue(int shift = 0)
  {
   if(shift < 0 || shift >= ArraySize(m_maSlowBuffer))
      return 0.0;
   
   return m_maSlowBuffer[shift];
  }
//+------------------------------------------------------------------+
