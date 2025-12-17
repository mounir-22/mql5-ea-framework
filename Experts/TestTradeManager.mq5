//+------------------------------------------------------------------+
//|                                          TestTradeManager.mq5    |
//|                             Test Expert Advisor for TradeManager |
//+------------------------------------------------------------------+
#property copyright "MQL5 Framework Contributors"
#property link      "https://github.com/mql5-framework"
#property version   "1.00"
#property strict

#include <MyEAFramework/Trade/TradeManager.mqh>

//--- Input Parameters
input int      InpMagicNumber = 123456;        // Magic Number
input double   InpLotSize = 0.01;              // Lot Size
input int      InpStopLossPips = 50;           // Stop Loss (pips)
input int      InpTakeProfitPips = 100;        // Take Profit (pips)
input bool     InpEnableBreakEven = true;      // Enable Break-Even
input double   InpBETrigger = 20;              // Break-Even Trigger (pips)
input double   InpBEOffset = 1;                // Break-Even Offset (pips)
input bool     InpEnableTrailing = true;       // Enable Trailing Stop
input double   InpTrailingStart = 30;          // Trailing Start (pips)
input double   InpTrailingStep = 1;            // Trailing Step (pips)
input double   InpTrailingDistance = 15;       // Trailing Distance (pips)

//--- Global Variables
CTradeManager *g_tradeManager = NULL;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   Print("=== TestTradeManager EA Started ===");
   
   // Create TradeManager instance
   g_tradeManager = new CTradeManager(InpMagicNumber, _Symbol, 10);
   
   if(g_tradeManager == NULL)
     {
      Print("ERROR: Failed to create TradeManager");
      return INIT_FAILED;
     }
   
   // Configure Break-Even
   if(InpEnableBreakEven)
      g_tradeManager.setBreakEvenParameters(InpBETrigger, InpBEOffset);
   
   // Configure Trailing Stop
   if(InpEnableTrailing)
      g_tradeManager.setTrailingParameters(InpTrailingStart, InpTrailingStep, InpTrailingDistance);
   
   Print("TradeManager initialized successfully");
   Print("Magic Number: ", InpMagicNumber);
   Print("Symbol: ", _Symbol);
   Print("Lot Size: ", InpLotSize);
   
   return INIT_SUCCEEDED;
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   Print("=== TestTradeManager EA Stopped ===");
   Print("Reason: ", reason);
   
   // Clean up
   if(g_tradeManager != NULL)
     {
      delete g_tradeManager;
      g_tradeManager = NULL;
     }
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   // Test 1: Check if we can open positions
   static bool testBuyDone = false;
   static bool testSellDone = false;
   
   // Wait for a few ticks
   static int tickCount = 0;
   tickCount++;
   
   // Test Buy Order (after 5 ticks)
   if(!testBuyDone && tickCount == 5)
     {
      Print("\n=== TEST 1: Opening BUY Position ===");
      
      double sl = 0;
      double tp = 0;
      
      if(InpStopLossPips > 0)
        {
         double slDistance = InpStopLossPips * _Point * 10; // Convert pips to price
         sl = SymbolInfoDouble(_Symbol, SYMBOL_ASK) - slDistance;
        }
      
      if(InpTakeProfitPips > 0)
        {
         double tpDistance = InpTakeProfitPips * _Point * 10;
         tp = SymbolInfoDouble(_Symbol, SYMBOL_ASK) + tpDistance;
        }
      
      bool result = g_tradeManager.openBuy(InpLotSize, sl, tp, "Test Buy");
      
      if(result)
        {
         Print("✓ BUY position opened successfully");
         Print("Ticket: ", g_tradeManager.getLastDealTicket());
         testBuyDone = true;
        }
      else
        {
         Print("✗ BUY position FAILED");
         Print("Error: ", g_tradeManager.getLastReturnCodeDescription());
        }
     }
   
   // Test Sell Order (after 10 ticks)
   if(!testSellDone && tickCount == 10)
     {
      Print("\n=== TEST 2: Opening SELL Position ===");
      
      double sl = 0;
      double tp = 0;
      
      if(InpStopLossPips > 0)
        {
         double slDistance = InpStopLossPips * _Point * 10;
         sl = SymbolInfoDouble(_Symbol, SYMBOL_BID) + slDistance;
        }
      
      if(InpTakeProfitPips > 0)
        {
         double tpDistance = InpTakeProfitPips * _Point * 10;
         tp = SymbolInfoDouble(_Symbol, SYMBOL_BID) - tpDistance;
        }
      
      bool result = g_tradeManager.openSell(InpLotSize, sl, tp, "Test Sell");
      
      if(result)
        {
         Print("✓ SELL position opened successfully");
         Print("Ticket: ", g_tradeManager.getLastDealTicket());
         testSellDone = true;
        }
      else
        {
         Print("✗ SELL position FAILED");
         Print("Error: ", g_tradeManager.getLastReturnCodeDescription());
        }
     }
   
   // Test 3: Manage Break-Even
   if(InpEnableBreakEven)
      g_tradeManager.manageBreakEven();
   
   // Test 4: Manage Trailing Stop
   if(InpEnableTrailing)
      g_tradeManager.manageTrailingStop();
   
   // Display position statistics every 100 ticks
   if(tickCount % 100 == 0)
     {
      Print("\n=== Position Statistics ===");
      Print("Total Positions: ", g_tradeManager.getTotalPositions());
      Print("My Positions: ", g_tradeManager.getPositionsByMagic());
      Print("Buy Positions: ", g_tradeManager.countBuyPositions());
      Print("Sell Positions: ", g_tradeManager.countSellPositions());
      Print("Total Profit: ", g_tradeManager.getTotalProfit(), " ", AccountInfoString(ACCOUNT_CURRENCY));
     }
  }

//+------------------------------------------------------------------+
//| Trade event handler                                              |
//+------------------------------------------------------------------+
void OnTrade()
  {
   Print("\n=== TRADE EVENT DETECTED ===");
   Print("Time: ", TimeCurrent());
  }
//+------------------------------------------------------------------+