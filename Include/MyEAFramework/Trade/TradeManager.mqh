//+------------------------------------------------------------------+
//|                                                 TradeManager.mqh |
//|                                      MQL5 EA Framework Trade Class|
//|                        Trade Execution & Position Management Logic|
//+------------------------------------------------------------------+
#property copyright "MQL5 Framework Contributors"
#property link      "https://github.com/mql5-framework"
#property version   "1.00"
#property strict

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>

//+------------------------------------------------------------------+
//| Trade Manager Class                                              |
//| Wraps CTrade and provides enhanced trade management features     |
//+------------------------------------------------------------------+
class CTradeManager
  {
private:
   CTrade            m_trade;                  // MQL5 Standard Trade object
   CPositionInfo     m_position;               // Position info object
   COrderInfo        m_order;                  // Order info object
   
   int               m_magicNumber;            // EA identifier
   ulong             m_deviation;              // Max price deviation in points
   string            m_symbol;                 // Trading symbol
   
   double            m_breakEvenTriggerPips;   // Pips profit to activate BE
   double            m_breakEvenOffsetPips;    // Offset from entry for BE stop
   double            m_trailingStartPips;      // Pips profit to start trailing
   double            m_trailingStepPips;       // Trailing stop step in pips
   double            m_trailingDistancePips;   // Trailing distance from price
   
   // Private helper methods
   double            pipsToPrice(double pips, string symbol);
   double            priceToPips(double priceDistance, string symbol);
   bool              modifyPosition(ulong ticket, double sl, double tp);
   
public:
   // Constructor & Destructor
                     CTradeManager(int magicNumber, 
                                   string symbol = NULL,
                                   ulong deviation = 10);
                    ~CTradeManager(void);
   
   // Core trading methods
   bool              openBuy(double volume, 
                            double stopLoss = 0.0, 
                            double takeProfit = 0.0,
                            string comment = "");
   bool              openSell(double volume, 
                             double stopLoss = 0.0, 
                             double takeProfit = 0.0,
                             string comment = "");
   bool              closeBuy(ulong ticket, double volume = 0.0);
   bool              closeSell(ulong ticket, double volume = 0.0);
   bool              closePosition(ulong ticket);
   bool              closeAllPositions(void);
   
   // Position modification
   bool              modifyStopLoss(ulong ticket, double newStopLoss);
   bool              modifyTakeProfit(ulong ticket, double newTakeProfit);
   bool              modifySLTP(ulong ticket, double stopLoss, double takeProfit);
   
   // Break-Even functionality
   bool              setBreakEven(ulong ticket);
   void              manageBreakEven(void);
   void              setBreakEvenParameters(double triggerPips, double offsetPips);
   
   // Trailing Stop functionality
   bool              setTrailingStop(ulong ticket);
   void              manageTrailingStop(void);
   void              setTrailingParameters(double startPips, double stepPips, double distancePips);
   
   // Position information
   int               getTotalPositions(void);
   int               getPositionsByMagic(void);
   double            getTotalVolume(void);
   bool              isPositionOpen(ulong ticket);
   double            getPositionProfit(ulong ticket);
   double            getPositionProfitPips(ulong ticket);
   
   // Trade statistics
   int               countBuyPositions(void);
   int               countSellPositions(void);
   double            getTotalProfit(void);
   
   // Getters
   int               getMagicNumber(void) const { return m_magicNumber; }
   CTrade*           getTradeObject(void) { return GetPointer(m_trade); }
   ulong             getLastDealTicket(void) const { return m_trade.ResultDeal(); }
   uint              getLastReturnCode(void) const { return m_trade.ResultRetcode(); }
   string            getLastReturnCodeDescription(void) const { return m_trade.ResultRetcodeDescription(); }
  };

//+------------------------------------------------------------------+
//| Constructor                                                       |
//+------------------------------------------------------------------+
CTradeManager::CTradeManager(int magicNumber, 
                             string symbol = NULL,
                             ulong deviation = 10)
   : m_magicNumber(magicNumber),
     m_deviation(deviation),
     m_breakEvenTriggerPips(20.0),
     m_breakEvenOffsetPips(1.0),
     m_trailingStartPips(30.0),
     m_trailingStepPips(1.0),
     m_trailingDistancePips(15.0)
  {
   // Set symbol
   m_symbol = (symbol == NULL || symbol == "") ? _Symbol : symbol;
   
   // Configure CTrade object
   m_trade.SetExpertMagicNumber(m_magicNumber);
   m_trade.SetDeviationInPoints(m_deviation);
   m_trade.SetTypeFilling(ORDER_FILLING_FOK);
   m_trade.SetAsyncMode(false);
   
   // Try different filling modes if FOK fails
   ENUM_ORDER_TYPE_FILLING filling = (ENUM_ORDER_TYPE_FILLING)SymbolInfoInteger(m_symbol, SYMBOL_FILLING_MODE);
   if((filling & ORDER_FILLING_FOK) == ORDER_FILLING_FOK)
      m_trade.SetTypeFilling(ORDER_FILLING_FOK);
   else if((filling & ORDER_FILLING_IOC) == ORDER_FILLING_IOC)
      m_trade.SetTypeFilling(ORDER_FILLING_IOC);
   else
      m_trade.SetTypeFilling(ORDER_FILLING_RETURN);
   
   Print("[TradeManager] Initialized - Magic: ", m_magicNumber, 
         " | Symbol: ", m_symbol, " | Deviation: ", m_deviation);
  }

//+------------------------------------------------------------------+
//| Destructor                                                        |
//+------------------------------------------------------------------+
CTradeManager::~CTradeManager(void)
  {
   Print("[TradeManager] Destroyed");
  }

//+------------------------------------------------------------------+
//| Open Buy Position                                                 |
//+------------------------------------------------------------------+
bool CTradeManager::openBuy(double volume, 
                            double stopLoss = 0.0, 
                            double takeProfit = 0.0,
                            string comment = "")
  {
   double price = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
   
   if(comment == "")
      comment = "Buy " + m_symbol;
   
   bool result = m_trade.Buy(volume, m_symbol, price, stopLoss, takeProfit, comment);
   
   if(result)
     {
      Print("[TradeManager] BUY opened: Ticket=", m_trade.ResultOrder(), 
            " | Volume=", volume, " | Price=", price, " | SL=", stopLoss, " | TP=", takeProfit);
     }
   else
     {
      Print("[TradeManager] BUY FAILED: ", m_trade.ResultRetcodeDescription(), 
            " (Code: ", m_trade.ResultRetcode(), ")");
     }
   
   return result;
  }

//+------------------------------------------------------------------+
//| Open Sell Position                                                |
//+------------------------------------------------------------------+
bool CTradeManager::openSell(double volume, 
                             double stopLoss = 0.0, 
                             double takeProfit = 0.0,
                             string comment = "")
  {
   double price = SymbolInfoDouble(m_symbol, SYMBOL_BID);
   
   if(comment == "")
      comment = "Sell " + m_symbol;
   
   bool result = m_trade.Sell(volume, m_symbol, price, stopLoss, takeProfit, comment);
   
   if(result)
     {
      Print("[TradeManager] SELL opened: Ticket=", m_trade.ResultOrder(), 
            " | Volume=", volume, " | Price=", price, " | SL=", stopLoss, " | TP=", takeProfit);
     }
   else
     {
      Print("[TradeManager] SELL FAILED: ", m_trade.ResultRetcodeDescription(), 
            " (Code: ", m_trade.ResultRetcode(), ")");
     }
   
   return result;
  }

//+------------------------------------------------------------------+
//| Close Position by Ticket                                         |
//+------------------------------------------------------------------+
bool CTradeManager::closePosition(ulong ticket)
  {
   if(!m_position.SelectByTicket(ticket))
     {
      Print("[TradeManager] Position not found: ", ticket);
      return false;
     }
   
   bool result = m_trade.PositionClose(ticket);
   
   if(result)
      Print("[TradeManager] Position closed: ", ticket);
   else
      Print("[TradeManager] Close FAILED: ", m_trade.ResultRetcodeDescription());
   
   return result;
  }

//+------------------------------------------------------------------+
//| Close All Positions with Current Magic Number                    |
//+------------------------------------------------------------------+
bool CTradeManager::closeAllPositions(void)
  {
   int total = PositionsTotal();
   int closed = 0;
   
   for(int i = total - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      
      if(ticket > 0 && m_position.SelectByTicket(ticket))
        {
         if(m_position.Magic() == m_magicNumber && m_position.Symbol() == m_symbol)
           {
            if(m_trade.PositionClose(ticket))
               closed++;
           }
        }
     }
   
   Print("[TradeManager] Closed ", closed, " of ", total, " positions");
   return (closed > 0);
  }

//+------------------------------------------------------------------+
//| Modify Stop Loss and Take Profit                                 |
//+------------------------------------------------------------------+
bool CTradeManager::modifySLTP(ulong ticket, double stopLoss, double takeProfit)
  {
   if(!m_position.SelectByTicket(ticket))
      return false;
   
   bool result = m_trade.PositionModify(ticket, stopLoss, takeProfit);
   
   if(result)
      Print("[TradeManager] Position modified: Ticket=", ticket, " | SL=", stopLoss, " | TP=", takeProfit);
   else
      Print("[TradeManager] Modify FAILED: ", m_trade.ResultRetcodeDescription());
   
   return result;
  }

//+------------------------------------------------------------------+
//| Modify Stop Loss Only                                            |
//+------------------------------------------------------------------+
bool CTradeManager::modifyStopLoss(ulong ticket, double newStopLoss)
  {
   if(!m_position.SelectByTicket(ticket))
      return false;
   
   double currentTP = m_position.TakeProfit();
   return modifySLTP(ticket, newStopLoss, currentTP);
  }

//+------------------------------------------------------------------+
//| Modify Take Profit Only                                          |
//+------------------------------------------------------------------+
bool CTradeManager::modifyTakeProfit(ulong ticket, double newTakeProfit)
  {
   if(!m_position.SelectByTicket(ticket))
      return false;
   
   double currentSL = m_position.StopLoss();
   return modifySLTP(ticket, currentSL, newTakeProfit);
  }

//+------------------------------------------------------------------+
//| Set Break-Even for Specific Position                             |
//+------------------------------------------------------------------+
bool CTradeManager::setBreakEven(ulong ticket)
  {
   if(!m_position.SelectByTicket(ticket))
      return false;
   
   double entryPrice = m_position.PriceOpen();
   double currentSL = m_position.StopLoss();
   ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)m_position.Type();
   
   // Calculate current profit in pips
   double currentPrice = (posType == POSITION_TYPE_BUY) ? 
                        SymbolInfoDouble(m_symbol, SYMBOL_BID) : 
                        SymbolInfoDouble(m_symbol, SYMBOL_ASK);
   double profitPips = priceToPips(MathAbs(currentPrice - entryPrice), m_symbol);
   
   // Check if profit meets trigger threshold
   if(profitPips < m_breakEvenTriggerPips)
      return false;
   
   // Calculate break-even price with offset
   double bePrice;
   double offset = pipsToPrice(m_breakEvenOffsetPips, m_symbol);
   
   if(posType == POSITION_TYPE_BUY)
     {
      bePrice = entryPrice + offset;
      // Only move SL up, never down
      if(currentSL > 0 && currentSL >= bePrice)
         return false;
     }
   else // SELL
     {
      bePrice = entryPrice - offset;
      // Only move SL down, never up
      if(currentSL > 0 && currentSL <= bePrice)
         return false;
     }
   
   bool result = modifyStopLoss(ticket, bePrice);
   
   if(result)
      Print("[TradeManager] Break-Even set: Ticket=", ticket, " | BE Price=", bePrice);
   
   return result;
  }

//+------------------------------------------------------------------+
//| Manage Break-Even for All Positions                              |
//+------------------------------------------------------------------+
void CTradeManager::manageBreakEven(void)
  {
   int total = PositionsTotal();
   
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      
      if(ticket > 0 && m_position.SelectByTicket(ticket))
        {
         if(m_position.Magic() == m_magicNumber && m_position.Symbol() == m_symbol)
            setBreakEven(ticket);
        }
     }
  }

//+------------------------------------------------------------------+
//| Set Trailing Stop for Specific Position                          |
//+------------------------------------------------------------------+
bool CTradeManager::setTrailingStop(ulong ticket)
  {
   if(!m_position.SelectByTicket(ticket))
      return false;
   
   double entryPrice = m_position.PriceOpen();
   double currentSL = m_position.StopLoss();
   ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)m_position.Type();
   
   // Get current market price
   double currentPrice = (posType == POSITION_TYPE_BUY) ? 
                        SymbolInfoDouble(m_symbol, SYMBOL_BID) : 
                        SymbolInfoDouble(m_symbol, SYMBOL_ASK);
   
   // Calculate profit in pips
   double profitPips = priceToPips(MathAbs(currentPrice - entryPrice), m_symbol);
   
   // Check if profit meets trailing start threshold
   if(profitPips < m_trailingStartPips)
      return false;
   
   // Calculate new trailing stop
   double newSL;
   double trailDistance = pipsToPrice(m_trailingDistancePips, m_symbol);
   double step = pipsToPrice(m_trailingStepPips, m_symbol);
   
   if(posType == POSITION_TYPE_BUY)
     {
      newSL = currentPrice - trailDistance;
      // Only move SL up, and only if it's better than current SL
      if(currentSL > 0 && newSL <= currentSL + step)
         return false;
     }
   else // SELL
     {
      newSL = currentPrice + trailDistance;
      // Only move SL down, and only if it's better than current SL
      if(currentSL > 0 && newSL >= currentSL - step)
         return false;
     }
   
   bool result = modifyStopLoss(ticket, newSL);
   
   if(result)
      Print("[TradeManager] Trailing Stop updated: Ticket=", ticket, " | New SL=", newSL);
   
   return result;
  }

//+------------------------------------------------------------------+
//| Manage Trailing Stop for All Positions                           |
//+------------------------------------------------------------------+
void CTradeManager::manageTrailingStop(void)
  {
   int total = PositionsTotal();
   
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      
      if(ticket > 0 && m_position.SelectByTicket(ticket))
        {
         if(m_position.Magic() == m_magicNumber && m_position.Symbol() == m_symbol)
            setTrailingStop(ticket);
        }
     }
  }

//+------------------------------------------------------------------+
//| Get Total Positions Count                                        |
//+------------------------------------------------------------------+
int CTradeManager::getTotalPositions(void)
  {
   return PositionsTotal();
  }

//+------------------------------------------------------------------+
//| Get Positions Count by Magic Number                              |
//+------------------------------------------------------------------+
int CTradeManager::getPositionsByMagic(void)
  {
   int count = 0;
   int total = PositionsTotal();
   
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      
      if(ticket > 0 && m_position.SelectByTicket(ticket))
        {
         if(m_position.Magic() == m_magicNumber && m_position.Symbol() == m_symbol)
            count++;
        }
     }
   
   return count;
  }

//+------------------------------------------------------------------+
//| Count Buy Positions                                              |
//+------------------------------------------------------------------+
int CTradeManager::countBuyPositions(void)
  {
   int count = 0;
   int total = PositionsTotal();
   
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      
      if(ticket > 0 && m_position.SelectByTicket(ticket))
        {
         if(m_position.Magic() == m_magicNumber && 
            m_position.Symbol() == m_symbol &&
            m_position.Type() == POSITION_TYPE_BUY)
            count++;
        }
     }
   
   return count;
  }

//+------------------------------------------------------------------+
//| Count Sell Positions                                             |
//+------------------------------------------------------------------+
int CTradeManager::countSellPositions(void)
  {
   int count = 0;
   int total = PositionsTotal();
   
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      
      if(ticket > 0 && m_position.SelectByTicket(ticket))
        {
         if(m_position.Magic() == m_magicNumber && 
            m_position.Symbol() == m_symbol &&
            m_position.Type() == POSITION_TYPE_SELL)
            count++;
        }
     }
   
   return count;
  }

//+------------------------------------------------------------------+
//| Get Total Profit for All Positions                               |
//+------------------------------------------------------------------+
double CTradeManager::getTotalProfit(void)
  {
   double totalProfit = 0.0;
   int total = PositionsTotal();
   
   for(int i = 0; i < total; i++)
     {
      ulong ticket = PositionGetTicket(i);
      
      if(ticket > 0 && m_position.SelectByTicket(ticket))
        {
         if(m_position.Magic() == m_magicNumber && m_position.Symbol() == m_symbol)
            totalProfit += m_position.Profit() + m_position.Swap() + m_position.Commission();
        }
     }
   
   return totalProfit;
  }

//+------------------------------------------------------------------+
//| Get Position Profit in Pips                                      |
//+------------------------------------------------------------------+
double CTradeManager::getPositionProfitPips(ulong ticket)
  {
   if(!m_position.SelectByTicket(ticket))
      return 0.0;
   
   double entryPrice = m_position.PriceOpen();
   ENUM_POSITION_TYPE posType = (ENUM_POSITION_TYPE)m_position.Type();
   
   double currentPrice = (posType == POSITION_TYPE_BUY) ? 
                        SymbolInfoDouble(m_symbol, SYMBOL_BID) : 
                        SymbolInfoDouble(m_symbol, SYMBOL_ASK);
   
   double profitDistance = (posType == POSITION_TYPE_BUY) ? 
                          (currentPrice - entryPrice) : 
                          (entryPrice - currentPrice);
   
   return priceToPips(profitDistance, m_symbol);
  }

//+------------------------------------------------------------------+
//| Convert Pips to Price                                            |
//+------------------------------------------------------------------+
double CTradeManager::pipsToPrice(double pips, string symbol)
  {
   double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   
   double multiplier = (digits == 3 || digits == 5) ? 10.0 : 1.0;
   
   return pips * point * multiplier;
  }

//+------------------------------------------------------------------+
//| Convert Price Distance to Pips                                   |
//+------------------------------------------------------------------+
double CTradeManager::priceToPips(double priceDistance, string symbol)
  {
   double point = SymbolInfoDouble(symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
   
   double multiplier = (digits == 3 || digits == 5) ? 10.0 : 1.0;
   
   if(point > 0)
      return priceDistance / (point * multiplier);
   
   return 0.0;
  }

//+------------------------------------------------------------------+
//| Set Break-Even Parameters                                        |
//+------------------------------------------------------------------+
void CTradeManager::setBreakEvenParameters(double triggerPips, double offsetPips)
  {
   m_breakEvenTriggerPips = triggerPips;
   m_breakEvenOffsetPips = offsetPips;
   
   Print("[TradeManager] Break-Even parameters set: Trigger=", triggerPips, 
         " pips | Offset=", offsetPips, " pips");
  }

//+------------------------------------------------------------------+
//| Set Trailing Stop Parameters                                     |
//+------------------------------------------------------------------+
void CTradeManager::setTrailingParameters(double startPips, double stepPips, double distancePips)
  {
   m_trailingStartPips = startPips;
   m_trailingStepPips = stepPips;
   m_trailingDistancePips = distancePips;
   
   Print("[TradeManager] Trailing Stop parameters set: Start=", startPips, 
         " pips | Step=", stepPips, " pips | Distance=", distancePips, " pips");
  }

//+------------------------------------------------------------------+
//| Check if Position is Open                                        |
//+------------------------------------------------------------------+
bool CTradeManager::isPositionOpen(ulong ticket)
  {
   return m_position.SelectByTicket(ticket);
  }

//+------------------------------------------------------------------+
//| Get Position Profit                                              |
//+------------------------------------------------------------------+
double CTradeManager::getPositionProfit(ulong ticket)
  {
   if(!m_position.SelectByTicket(ticket))
      return 0.0;
   
   return m_position.Profit() + m_position.Swap() + m_position.Commission();
  }
//+------------------------------------------------------------------+
