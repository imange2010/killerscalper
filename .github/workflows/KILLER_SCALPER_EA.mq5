
//+------------------------------------------------------------------+
//|                    KILLER_SCALPER_EA.mq5                         |
//|                    KILLER SCALPER                                |
//|                    Educational starter EA                        |
//+------------------------------------------------------------------+
#property strict
#property version "1.00"
#property description "KILLER SCALPER - EMA and RSI trading robot"

input bool AllowLiveTrading = false;
input double LotSize = 0.01;
input int StopLossPoints = 300;
input int TakeProfitPoints = 600;
input int FastEMA = 9;
input int SlowEMA = 21;
input int RSIPeriod = 14;
input double BuyRSI = 55.0;
input double SellRSI = 45.0;
input ulong MagicNumber = 20261204;

int fastHandle;
int slowHandle;
int rsiHandle;

datetime lastBar = 0;

//+------------------------------------------------------------------+
int OnInit()
{
   if(LotSize <= 0 || FastEMA <= 0 ||
      SlowEMA <= FastEMA || RSIPeriod <= 0)
   {
      Print("Invalid input settings");
      return INIT_PARAMETERS_INCORRECT;
   }

   fastHandle = iMA(_Symbol, PERIOD_M1, FastEMA, 0,
                    MODE_EMA, PRICE_CLOSE);

   slowHandle = iMA(_Symbol, PERIOD_M1, SlowEMA, 0,
                    MODE_EMA, PRICE_CLOSE);

   rsiHandle = iRSI(_Symbol, PERIOD_M1, RSIPeriod,
                    PRICE_CLOSE);

   if(fastHandle == INVALID_HANDLE ||
      slowHandle == INVALID_HANDLE ||
      rsiHandle == INVALID_HANDLE)
   {
      Print("Indicator initialization failed");
      return INIT_FAILED;
   }

   Print("KILLER SCALPER initialized successfully");
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(fastHandle);
   IndicatorRelease(slowHandle);
   IndicatorRelease(rsiHandle);
}

//+------------------------------------------------------------------+
void OnTick()
{
   if(!AllowLiveTrading)
      return;

   datetime currentBar = iTime(_Symbol, PERIOD_M1, 0);

   if(currentBar == 0 || currentBar == lastBar)
      return;

   lastBar = currentBar;

   if(PositionSelect(_Symbol))
      return;

   double fast[2], slow[2], rsi[2];

   if(CopyBuffer(fastHandle, 0, 1, 2, fast) != 2)
      return;

   if(CopyBuffer(slowHandle, 0, 1, 2, slow) != 2)
      return;

   if(CopyBuffer(rsiHandle, 0, 1, 2, rsi) != 2)
      return;

   bool buySignal =
      fast[1] > slow[1] &&
      fast[0] <= slow[0] &&
      rsi[0] >= BuyRSI;

   bool sellSignal =
      fast[1] < slow[1] &&
      fast[0] >= slow[0] &&
      rsi[0] <= SellRSI;

   if(buySignal)
      OpenTrade(ORDER_TYPE_BUY);

   if(sellSignal)
      OpenTrade(ORDER_TYPE_SELL);
}

//+------------------------------------------------------------------+
void OpenTrade(ENUM_ORDER_TYPE orderType)
{
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   double price = (orderType == ORDER_TYPE_BUY) ? ask : bid;

   double sl, tp;

   if(orderType == ORDER_TYPE_BUY)
   {
      sl = price - StopLossPoints * point;
      tp = price + TakeProfitPoints * point;
   }
   else
   {
      sl = price + StopLossPoints * point;
      tp = price - TakeProfitPoints * point;
   }

   MqlTradeRequest request = {};
   MqlTradeResult result = {};

   request.action = TRADE_ACTION_DEAL;
   request.symbol = _Symbol;
   request.volume = LotSize;
   request.type = orderType;
   request.price = NormalizeDouble(price, digits);
   request.sl = NormalizeDouble(sl, digits);
   request.tp = NormalizeDouble(tp, digits);
   request.magic = MagicNumber;
   request.deviation = 20;
   request.type_filling =
      (ENUM_ORDER_TYPE_FILLING)SymbolInfoInteger(
         _Symbol, SYMBOL_FILLING_MODE);

   if(!OrderSend(request, result))
   {
      Print("Order failed: ", GetLastError());
      return;
   }

   Print("Trade result: ", result.retcode);
}
//+------------------------------------------------------------------+

