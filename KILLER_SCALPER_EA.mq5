//+------------------------------------------------------------------+
//|                                             KILLER_SCALPER_EA.mq5 |
//|                 Educational starter EA - demo testing only       |
//+------------------------------------------------------------------+
#property strict
#property version   "1.00"
#property description "KILLER SCALPER - EMA trend + RSI confirmation starter EA"

#include <Trade/Trade.mqh>

CTrade trade;

// --- Safety: live trading is blocked by default.
input bool   AllowLiveTrading       = false;
input double RiskPercent            = 0.50;   // Risk per trade (% of balance)
input int    FastEMAPeriod           = 9;
input int    SlowEMAPeriod           = 21;
input int    RSIPeriod                = 14;
input int    ATRPeriod                = 14;
input double ATRStopMultiplier       = 1.5;
input double RewardRiskRatio         = 1.5;
input int    MaxSpreadPoints         = 30;
input ulong  MagicNumber             = 20261203;
input int    SlippagePoints          = 10;

int fastEMAHandle = INVALID_HANDLE;
int slowEMAHandle = INVALID_HANDLE;
int rsiHandle     = INVALID_HANDLE;
int atrHandle     = INVALID_HANDLE;
datetime lastBarTime = 0;

//+------------------------------------------------------------------+
int OnInit()
{
   if(RiskPercent <= 0.0 || RiskPercent > 2.0)
   {
      Print("RiskPercent must be greater than 0 and no more than 2%.");
      return INIT_PARAMETERS_INCORRECT;
   }

   if(FastEMAPeriod <= 0 || SlowEMAPeriod <= FastEMAPeriod ||
      RSIPeriod <= 0 || ATRPeriod <= 0 ||
      ATRStopMultiplier <= 0.0 || RewardRiskRatio <= 0.0)
   {
      Print("Invalid indicator or risk settings.");
      return INIT_PARAMETERS_INCORRECT;
   }

   // Prevent accidental live trading unless the user explicitly changes the input.
   if(!AllowLiveTrading &&
      AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_REAL)
   {
      Print("KILLER SCALPER safety lock: live accounts are blocked. Use a demo account.");
      return INIT_FAILED;
   }

   fastEMAHandle = iMA(_Symbol, _Period, FastEMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
   slowEMAHandle = iMA(_Symbol, _Period, SlowEMAPeriod, 0, MODE_EMA, PRICE_CLOSE);
   rsiHandle     = iRSI(_Symbol, _Period, RSIPeriod, PRICE_CLOSE);
   atrHandle     = iATR(_Symbol, _Period, ATRPeriod);

   if(fastEMAHandle == INVALID_HANDLE || slowEMAHandle == INVALID_HANDLE ||
      rsiHandle == INVALID_HANDLE || atrHandle == INVALID_HANDLE)
   {
      Print("Could not create indicator handles. Error: ", GetLastError());
      return INIT_FAILED;
   }

   trade.SetExpertMagicNumber(MagicNumber);
   trade.SetDeviationInPoints(SlippagePoints);
   trade.SetTypeFillingBySymbol(_Symbol);

   Print("KILLER SCALPER initialized on ", _Symbol, " / ", EnumToString(_Period),
         ". Demo testing is strongly recommended.");
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   if(fastEMAHandle != INVALID_HANDLE) IndicatorRelease(fastEMAHandle);
   if(slowEMAHandle != INVALID_HANDLE) IndicatorRelease(slowEMAHandle);
   if(rsiHandle     != INVALID_HANDLE) IndicatorRelease(rsiHandle);
   if(atrHandle     != INVALID_HANDLE) IndicatorRelease(atrHandle);
}

//+------------------------------------------------------------------+
void OnTick()
{
   if(!AllowLiveTrading &&
      AccountInfoInteger(ACCOUNT_TRADE_MODE) == ACCOUNT_TRADE_MODE_REAL)
      return;

   // Evaluate signals once per completed candle, not on every tick.
   datetime barTime = iTime(_Symbol, _Period, 0);
   if(barTime == 0 || barTime == lastBarTime)
      return;
   lastBarTime = barTime;

   if(Bars(_Symbol, _Period) < SlowEMAPeriod + 5)
      return;

   MqlTick tick;
   if(!SymbolInfoTick(_Symbol, tick))
      return;

   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   if(point <= 0.0)
      return;

   double spreadPoints = (tick.ask - tick.bid) / point;
   if(spreadPoints > MaxSpreadPoints)
   {
      Print("Spread filter: skipped signal. Spread points = ", spreadPoints);
      return;
   }

   if(HasOpenPositionForThisEA())
      return;

   double fast[3], slow[3], rsi[3], atr[3];
   ArraySetAsSeries(fast, true);
   ArraySetAsSeries(slow, true);
   ArraySetAsSeries(rsi, true);
   ArraySetAsSeries(atr, true);

   if(CopyBuffer(fastEMAHandle, 0, 0, 3, fast) < 3 ||
      CopyBuffer(slowEMAHandle, 0, 0, 3, slow) < 3 ||
      CopyBuffer(rsiHandle,     0, 0, 3, rsi)  < 3 ||
      CopyBuffer(atrHandle,     0, 0, 3, atr)  < 3)
   {
      Print("Not enough indicator data. Error: ", GetLastError());
      return;
   }

   // Use the last two completed candles: index 2 = older, index 1 = latest closed.
   bool bullishCross = (fast[2] <= slow[2] && fast[1] > slow[1]);
   bool bearishCross = (fast[2] >= slow[2] && fast[1] < slow[1]);

   if(atr[1] <= 0.0)
      return;

   if(bullishCross && rsi[1] > 50.0 && rsi[1] < 70.0)
      OpenTrade(ORDER_TYPE_BUY, tick, atr[1]);
   else if(bearishCross && rsi[1] < 50.0 && rsi[1] > 30.0)
      OpenTrade(ORDER_TYPE_SELL, tick, atr[1]);
}

//+------------------------------------------------------------------+
bool HasOpenPositionForThisEA()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;

      string symbol = PositionGetString(POSITION_SYMBOL);
      ulong magic = (ulong)PositionGetInteger(POSITION_MAGIC);

      if(symbol == _Symbol && magic == MagicNumber)
         return true;
   }
   return false;
}

//+------------------------------------------------------------------+
void OpenTrade(const ENUM_ORDER_TYPE orderType, const MqlTick &tick, const double atrValue)
{
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   if(point <= 0.0)
      return;

   double stopDistance = atrValue * ATRStopMultiplier;
   double minimumStop = (double)SymbolInfoInteger(_Symbol, SYMBOL_TRADE_STOPS_LEVEL) * point;
   if(stopDistance < minimumStop)
      stopDistance = minimumStop;

   double entry = (orderType == ORDER_TYPE_BUY) ? tick.ask : tick.bid;
   double stopLoss, takeProfit;

   if(orderType == ORDER_TYPE_BUY)
   {
      stopLoss   = NormalizeDouble(entry - stopDistance, digits);
      takeProfit = NormalizeDouble(entry + stopDistance * RewardRiskRatio, digits);
   }
   else
   {
      stopLoss   = NormalizeDouble(entry + stopDistance, digits);
      takeProfit = NormalizeDouble(entry - stopDistance * RewardRiskRatio, digits);
   }

   double volume = CalculateRiskBasedVolume(stopDistance);
   if(volume <= 0.0)
   {
      Print("Trade skipped: calculated volume is below broker minimum or risk data unavailable.");
      return;
   }

   bool sent = false;
   if(orderType == ORDER_TYPE_BUY)
      sent = trade.Buy(volume, _Symbol, 0.0, stopLoss, takeProfit, "KILLER SCALPER BUY");
   else
      sent = trade.Sell(volume, _Symbol, 0.0, stopLoss, takeProfit, "KILLER SCALPER SELL");

   if(!sent)
   {
      Print("Order failed. Retcode: ", trade.ResultRetcode(),
            " - ", trade.ResultRetcodeDescription());
   }
   else
   {
      Print("Order request completed. Volume: ", volume,
            " SL: ", stopLoss, " TP: ", takeProfit);
   }
}

//+------------------------------------------------------------------+
double CalculateRiskBasedVolume(const double stopDistance)
{
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskMoney = balance * (RiskPercent / 100.0);

   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double minLot    = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot    = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   double lotStep   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

   if(balance <= 0.0 || riskMoney <= 0.0 || stopDistance <= 0.0 ||
      tickSize <= 0.0 || tickValue <= 0.0 || minLot <= 0.0 ||
      maxLot < minLot || lotStep <= 0.0)
      return 0.0;

   double lossPerLot = (stopDistance / tickSize) * tickValue;
   if(lossPerLot <= 0.0)
      return 0.0;

   double rawVolume = riskMoney / lossPerLot;

   // Round DOWN so volume does not exceed the requested risk budget.
   double volume = MathFloor(rawVolume / lotStep) * lotStep;
   if(volume < minLot)
      return 0.0;
   if(volume > maxLot)
      volume = maxLot;

   int volumeDigits = 2;
   if(lotStep >= 1.0) volumeDigits = 0;
   else if(lotStep >= 0.1) volumeDigits = 1;
   else if(lotStep >= 0.01) volumeDigits = 2;
   else if(lotStep >= 0.001) volumeDigits = 3;

   return NormalizeDouble(volume, volumeDigits);
}
//+------------------------------------------------------------------+
