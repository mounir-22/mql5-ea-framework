//+------------------------------------------------------------------+
//|                                                 StrategyBase.mqh |
//|                                      MQL5 EA Framework Base Class |
//|                                   Abstract Strategy Base Template |
//+------------------------------------------------------------------+
#property copyright "MQL5 Framework Contributors"
#property link      "https://github.com/mql5-framework"
#property version   "1.00"
#property strict

//+------------------------------------------------------------------+
//| Abstract Base Class for Trading Strategies                       |
//| All concrete strategy implementations must inherit from this     |
//+------------------------------------------------------------------+
class CStrategyBase
  {
private:
   string            m_strategyName;      // Strategy identifier
   bool              m_isInitialized;     // Initialization status flag
   
protected:
   // Protected members accessible to derived classes
   string            m_symbol;            // Trading symbol
   ENUM_TIMEFRAMES   m_timeframe;         // Strategy timeframe
   int               m_magicNumber;       // Unique EA identifier
   
   // Constructor protection - only derived classes can instantiate
   CStrategyBase(string strategyName, string symbol, ENUM_TIMEFRAMES timeframe, int magicNumber);
   
   // Protected helper methods
   bool              validateInitialization(void);
   void              logMessage(string message, bool isError = false);
   
public:
   // Destructor
   virtual ~CStrategyBase(void);
   
   // Pure virtual methods - must be implemented by derived classes
   virtual int       onInit(void) = 0;
   virtual void      onDeinit(const int reason) = 0;
   virtual void      onTick(void) = 0;
   virtual void      onTrade(void) = 0;
   
   // Concrete methods with default implementation
   bool              isInitialized(void) const { return m_isInitialized; }
   string            getStrategyName(void) const { return m_strategyName; }
   string            getSymbol(void) const { return m_symbol; }
   ENUM_TIMEFRAMES   getTimeframe(void) const { return m_timeframe; }
   int               getMagicNumber(void) const { return m_magicNumber; }
   
   // Strategy lifecycle management
   void              setInitialized(bool status) { m_isInitialized = status; }
  };

//+------------------------------------------------------------------+
//| Protected Constructor                                             |
//+------------------------------------------------------------------+
CStrategyBase::CStrategyBase(string strategyName, string symbol, 
                             ENUM_TIMEFRAMES timeframe, int magicNumber)
   : m_strategyName(strategyName),
     m_symbol(symbol),
     m_timeframe(timeframe),
     m_magicNumber(magicNumber),
     m_isInitialized(false)
  {
   // Validate inputs
   if(m_symbol == "" || m_symbol == NULL)
      m_symbol = _Symbol;
      
   if(m_timeframe == PERIOD_CURRENT)
      m_timeframe = _Period;
      
   if(m_magicNumber <= 0)
     {
      logMessage("Warning: Invalid magic number. Using default.", false);
      m_magicNumber = 123456;
     }
     
   logMessage("Strategy Base Constructor: " + m_strategyName + " initialized", false);
  }

//+------------------------------------------------------------------+
//| Destructor                                                        |
//+------------------------------------------------------------------+
CStrategyBase::~CStrategyBase(void)
  {
   logMessage("Strategy Base Destructor: " + m_strategyName + " cleaned up", false);
  }

//+------------------------------------------------------------------+
//| Validate Initialization Status                                    |
//+------------------------------------------------------------------+
bool CStrategyBase::validateInitialization(void)
  {
   if(!m_isInitialized)
     {
      logMessage("Error: Strategy not properly initialized", true);
      return false;
     }
   return true;
  }

//+------------------------------------------------------------------+
//| Log Message to Journal                                           |
//+------------------------------------------------------------------+
void CStrategyBase::logMessage(string message, bool isError = false)
  {
   string prefix = "[" + m_strategyName + "] ";
   
   if(isError)
      Print(prefix + "ERROR: " + message);
   else
      Print(prefix + message);
  }
//+------------------------------------------------------------------+
