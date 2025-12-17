//+------------------------------------------------------------------+
//|                                                 ErrorHandler.mqh |
//|                                      MQL5 EA Framework Error Class|
//|                           Error Logging & Trade Result Handling  |
//+------------------------------------------------------------------+
#property copyright "MQL5 Framework Contributors"
#property link      "https://github.com/mql5-framework"
#property version   "1.00"
#property strict

//+------------------------------------------------------------------+
//| Error Handler Class                                              |
//| Provides human-readable error messages and logging functionality |
//+------------------------------------------------------------------+
class CErrorHandler
  {
private:
   string            m_logPrefix;             // Log message prefix
   bool              m_verboseMode;           // Detailed logging flag
   
   // Private helper method
   string            getTradeRetcodeDescription(uint retcode);
   
public:
   // Constructor & Destructor
                     CErrorHandler(string logPrefix = "EA", bool verbose = true);
                    ~CErrorHandler(void);
   
   // Error logging methods
   void              logTradeError(uint retcode, string operation);
   void              logError(string message, int errorCode = 0);
   void              logWarning(string message);
   void              logInfo(string message);
   void              logDebug(string message);
   
   // Error checking
   bool              isTradeSuccess(uint retcode);
   bool              isRetryableError(uint retcode);
   
   // Getters & Setters
   void              setVerboseMode(bool verbose) { m_verboseMode = verbose; }
   bool              isVerbose(void) const { return m_verboseMode; }
  };

//+------------------------------------------------------------------+
//| Constructor                                                       |
//+------------------------------------------------------------------+
CErrorHandler::CErrorHandler(string logPrefix = "EA", bool verbose = true)
   : m_logPrefix(logPrefix),
     m_verboseMode(verbose)
  {
   Print("[", m_logPrefix, "] Error Handler initialized | Verbose: ", 
         verbose ? "ON" : "OFF");
  }

//+------------------------------------------------------------------+
//| Destructor                                                        |
//+------------------------------------------------------------------+
CErrorHandler::~CErrorHandler(void)
  {
   Print("[", m_logPrefix, "] Error Handler destroyed");
  }

//+------------------------------------------------------------------+
//| Log Trade Operation Error with Human-Readable Description        |
//+------------------------------------------------------------------+
void CErrorHandler::logTradeError(uint retcode, string operation)
  {
   string description = getTradeRetcodeDescription(retcode);
   
   Print("[", m_logPrefix, "] TRADE ERROR in ", operation, 
         " | Code: ", retcode, " | ", description);
   
   // Additional context based on error type
   if(retcode == TRADE_RETCODE_INVALID_PRICE || 
      retcode == TRADE_RETCODE_PRICE_OFF ||
      retcode == TRADE_RETCODE_PRICE_CHANGED)
     {
      Print("[", m_logPrefix, "] Suggestion: Check price requotes or increase deviation");
     }
   else if(retcode == TRADE_RETCODE_NO_MONEY)
     {
      Print("[", m_logPrefix, "] Suggestion: Insufficient funds. Reduce lot size or deposit more");
     }
   else if(retcode == TRADE_RETCODE_MARKET_CLOSED)
     {
      Print("[", m_logPrefix, "] Suggestion: Wait for market to open");
     }
   else if(retcode == TRADE_RETCODE_INVALID_STOPS)
     {
      Print("[", m_logPrefix, "] Suggestion: Check stop loss/take profit levels against SYMBOL_TRADE_STOPS_LEVEL");
     }
  }

//+------------------------------------------------------------------+
//| Log General Error                                                |
//+------------------------------------------------------------------+
void CErrorHandler::logError(string message, int errorCode = 0)
  {
   if(errorCode > 0)
      Print("[", m_logPrefix, "] ERROR: ", message, " | Error Code: ", errorCode, 
            " | ", _LastError);
   else
      Print("[", m_logPrefix, "] ERROR: ", message);
  }

//+------------------------------------------------------------------+
//| Log Warning                                                       |
//+------------------------------------------------------------------+
void CErrorHandler::logWarning(string message)
  {
   Print("[", m_logPrefix, "] WARNING: ", message);
  }

//+------------------------------------------------------------------+
//| Log Information                                                   |
//+------------------------------------------------------------------+
void CErrorHandler::logInfo(string message)
  {
   if(m_verboseMode)
      Print("[", m_logPrefix, "] INFO: ", message);
  }

//+------------------------------------------------------------------+
//| Log Debug Information                                            |
//+------------------------------------------------------------------+
void CErrorHandler::logDebug(string message)
  {
   if(m_verboseMode)
      Print("[", m_logPrefix, "] DEBUG: ", message);
  }

//+------------------------------------------------------------------+
//| Check if Trade Operation was Successful                          |
//+------------------------------------------------------------------+
bool CErrorHandler::isTradeSuccess(uint retcode)
  {
   return (retcode == TRADE_RETCODE_DONE || 
           retcode == TRADE_RETCODE_DONE_PARTIAL ||
           retcode == TRADE_RETCODE_PLACED ||
           retcode == TRADE_RETCODE_NO_CHANGES);
  }

//+------------------------------------------------------------------+
//| Check if Error is Retryable                                      |
//+------------------------------------------------------------------+
bool CErrorHandler::isRetryableError(uint retcode)
  {
   return (retcode == TRADE_RETCODE_REQUOTE ||
           retcode == TRADE_RETCODE_PRICE_OFF ||
           retcode == TRADE_RETCODE_PRICE_CHANGED ||
           retcode == TRADE_RETCODE_TIMEOUT ||
           retcode == TRADE_RETCODE_CONNECTION);
  }

//+------------------------------------------------------------------+
//| Get Human-Readable Trade Return Code Description                 |
//+------------------------------------------------------------------+
string CErrorHandler::getTradeRetcodeDescription(uint retcode)
  {
   switch(retcode)
     {
      case TRADE_RETCODE_REQUOTE:
         return "Requote - price changed, retry with new price";
      case TRADE_RETCODE_REJECT:
         return "Request rejected by broker";
      case TRADE_RETCODE_CANCEL:
         return "Request canceled by trader";
      case TRADE_RETCODE_PLACED:
         return "Order placed successfully";
      case TRADE_RETCODE_DONE:
         return "Request completed successfully";
      case TRADE_RETCODE_DONE_PARTIAL:
         return "Request partially completed";
      case TRADE_RETCODE_ERROR:
         return "Request processing error";
      case TRADE_RETCODE_TIMEOUT:
         return "Request timeout - broker did not respond";
      case TRADE_RETCODE_INVALID:
         return "Invalid request";
      case TRADE_RETCODE_INVALID_VOLUME:
         return "Invalid volume in request";
      case TRADE_RETCODE_INVALID_PRICE:
         return "Invalid price in request";
      case TRADE_RETCODE_INVALID_STOPS:
         return "Invalid stops (SL/TP too close to market price)";
      case TRADE_RETCODE_TRADE_DISABLED:
         return "Trade is disabled for this symbol";
      case TRADE_RETCODE_MARKET_CLOSED:
         return "Market is closed";
      case TRADE_RETCODE_NO_MONEY:
         return "Insufficient funds to complete request";
      case TRADE_RETCODE_PRICE_CHANGED:
         return "Price changed during request processing";
      case TRADE_RETCODE_PRICE_OFF:
         return "No quotes to process request";
      case TRADE_RETCODE_INVALID_EXPIRATION:
         return "Invalid order expiration date";
      case TRADE_RETCODE_ORDER_CHANGED:
         return "Order state changed during processing";
      case TRADE_RETCODE_TOO_MANY_REQUESTS:
         return "Too many requests from client";
      case TRADE_RETCODE_NO_CHANGES:
         return "No changes in request (already in desired state)";
      case TRADE_RETCODE_SERVER_DISABLES_AT:
         return "Auto-trading disabled by server";
      case TRADE_RETCODE_CLIENT_DISABLES_AT:
         return "Auto-trading disabled by client terminal";
      case TRADE_RETCODE_LOCKED:
         return "Request locked for processing";
      case TRADE_RETCODE_FROZEN:
         return "Order or position frozen (locked by broker)";
      case TRADE_RETCODE_INVALID_FILL:
         return "Invalid order filling type";
      case TRADE_RETCODE_CONNECTION:
         return "No connection with trade server";
      case TRADE_RETCODE_ONLY_REAL:
         return "Operation allowed only for real accounts";
      case TRADE_RETCODE_LIMIT_ORDERS:
         return "Maximum number of pending orders reached";
      case TRADE_RETCODE_LIMIT_VOLUME:
         return "Maximum volume of orders and positions reached";
      case TRADE_RETCODE_INVALID_ORDER:
         return "Incorrect or prohibited order type";
      case TRADE_RETCODE_POSITION_CLOSED:
         return "Position with specified ticket already closed";
      case TRADE_RETCODE_INVALID_CLOSE_VOLUME:
         return "Close volume exceeds current position volume";
      case TRADE_RETCODE_CLOSE_ORDER_EXIST:
         return "Close order already exists for this position";
      case TRADE_RETCODE_LIMIT_POSITIONS:
         return "Maximum number of open positions reached";
      case TRADE_RETCODE_REJECT_CANCEL:
         return "Request to cancel order rejected";
      case TRADE_RETCODE_LONG_ONLY:
         return "Only long positions allowed for this symbol";
      case TRADE_RETCODE_SHORT_ONLY:
         return "Only short positions allowed for this symbol";
      case TRADE_RETCODE_CLOSE_ONLY:
         return "Only position closing allowed for this symbol";
      case TRADE_RETCODE_FIFO_CLOSE:
         return "Position must be closed in FIFO order";
      default:
         return "Unknown return code: " + IntegerToString(retcode);
     }
  }
//+------------------------------------------------------------------+
