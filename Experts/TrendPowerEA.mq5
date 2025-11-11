//+------------------------------------------------------------------+
//|                                                 TrendPowerEA.mq5 |
//|                                Multi-Indicator Confluence EA     |
//|                              Ichimoku + Alligator + ADX + RSI    |
//+------------------------------------------------------------------+
#property copyright "Misha70707"
#property link      "https://github.com/Misha70707/Mql5-"
#property version   "1.00"

// Include our library
#include <../Include/TrendPowerLib.mqh>
#include <Trade/Trade.mqh>

//--- Input parameters
input group "=== Trading Settings ==="
input int InpMagicNumber = 20241111;              // Magic Number
input string InpTradeComment = "TrendPower";      // Trade Comment
input bool InpTradeOnNewBar = true;               // Trade Only on New Bar
input int InpMinConfluence = 3;                   // Minimum Confluence (3-4)
input double InpMinConfluenceScore = 40.0;        // Minimum Confluence Score (0-100)

input group "=== Risk Management ==="
input double InpRiskPercent = 1.0;                // Risk Per Trade (%)
input double InpMaxRiskPercent = 5.0;             // Max Total Risk (%)
input int InpMaxPositions = 1;                    // Max Simultaneous Positions
input bool InpUseATRStops = true;                 // Use ATR-Based Stops
input double InpATRMultiplierSL = 2.0;            // ATR Multiplier for SL
input double InpATRMultiplierTP = 3.0;            // ATR Multiplier for TP
input double InpFixedStopLoss = 100;              // Fixed SL in Points (if not ATR)
input double InpFixedTakeProfit = 200;            // Fixed TP in Points (if not ATR)

input group "=== Advanced Features ==="
input bool InpUseTrailingStop = true;             // Use Trailing Stop
input double InpTrailingStopATR = 1.5;            // Trailing Stop (ATR multiplier)
input bool InpUseBreakeven = true;                // Move to Breakeven
input double InpBreakevenATR = 1.0;               // Breakeven Trigger (ATR multiplier)
input int InpBreakevenPoints = 10;                // Breakeven Plus Points

input group "=== Filters ==="
input bool InpFilterByADX = true;                 // Filter by ADX (only strong trends)
input double InpMinADX = 25.0;                    // Minimum ADX Value
input bool InpFilterByVolatility = true;          // Filter by Volatility
input double InpMaxVolatilityMultiplier = 2.0;    // Max ATR vs Average (filter high vol)

input group "=== Indicator Settings ==="
input int InpRSIPeriod = 14;                      // RSI Period
input int InpATRPeriod = 14;                      // ATR Period
input int InpADXPeriod = 14;                      // ADX Period

input group "=== Time Filter ==="
input bool InpUseTimeFilter = false;              // Use Trading Time Filter
input int InpStartHour = 8;                       // Start Trading Hour
input int InpEndHour = 18;                        // End Trading Hour

//--- Global variables
CTrendPowerAnalyzer *analyzer;
CTrade trade;
datetime last_bar_time = 0;
int positions_opened_today = 0;
datetime current_day = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   // Initialize trade object
   trade.SetExpertMagicNumber(InpMagicNumber);
   trade.SetMarginMode();
   trade.SetTypeFillingBySymbol(_Symbol);
   trade.SetDeviationInPoints(10);
   trade.LogLevel(LOG_LEVEL_ERRORS);

   // Create analyzer
   analyzer = new CTrendPowerAnalyzer(_Symbol, _Period);

   if(!analyzer.Init(InpRSIPeriod, InpATRPeriod, InpADXPeriod))
   {
      Print("Failed to initialize TrendPowerAnalyzer");
      delete analyzer;
      return INIT_FAILED;
   }

   // Initialize last bar time
   last_bar_time = iTime(_Symbol, _Period, 0);

   Print("==============================================");
   Print("  TREND POWER EA Initialized Successfully");
   Print("==============================================");
   Print("Symbol: ", _Symbol);
   Print("Timeframe: ", EnumToString(_Period));
   Print("Magic Number: ", InpMagicNumber);
   Print("Risk Per Trade: ", InpRiskPercent, "%");
   Print("Min Confluence: ", InpMinConfluence, " indicators");
   Print("Min Confluence Score: ", InpMinConfluenceScore);
   Print("ATR-Based Stops: ", InpUseATRStops ? "YES" : "NO");
   Print("Trailing Stop: ", InpUseTrailingStop ? "YES" : "NO");
   Print("Breakeven: ", InpUseBreakeven ? "YES" : "NO");
   Print("==============================================");

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   // Delete analyzer
   if(analyzer != NULL)
   {
      delete analyzer;
      analyzer = NULL;
   }

   Print("Trend Power EA deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick()
{
   // Check if new bar (if trading on new bar only)
   if(InpTradeOnNewBar)
   {
      datetime current_bar_time = iTime(_Symbol, _Period, 0);
      if(current_bar_time == last_bar_time)
         return; // Not a new bar yet

      last_bar_time = current_bar_time;
   }

   // Reset daily counter
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   int today = dt.day_of_year;

   if(current_day != today)
   {
      current_day = today;
      positions_opened_today = 0;
   }

   // Check time filter
   if(InpUseTimeFilter)
   {
      if(!IsWithinTradingHours())
         return;
   }

   // Check existing positions
   int current_positions = CountPositions(_Symbol, InpMagicNumber);

   // Manage existing positions (trailing stop, breakeven)
   if(current_positions > 0)
   {
      ManageOpenPositions();
   }

   // Check if we can open new positions
   if(current_positions >= InpMaxPositions)
      return;

   // Check total risk
   double total_risk = CalculateTotalRisk();
   if(total_risk >= InpMaxRiskPercent)
   {
      Print("Total risk limit reached: ", total_risk, "% >= ", InpMaxRiskPercent, "%");
      return;
   }

   // Get confluence analysis
   ConfluenceAnalysis confluence = analyzer.GetConfluenceAnalysis(InpMinConfluence);

   // Apply filters
   if(!PassesFilters(confluence))
      return;

   // Check for trading signals
   if(confluence.trade_allowed && MathAbs(confluence.confluence_score) >= InpMinConfluenceScore)
   {
      if(confluence.final_signal == SIGNAL_STRONG_BUY || confluence.final_signal == SIGNAL_BUY)
      {
         OpenBuyTrade(confluence);
      }
      else if(confluence.final_signal == SIGNAL_STRONG_SELL || confluence.final_signal == SIGNAL_SELL)
      {
         OpenSellTrade(confluence);
      }
   }
}

//+------------------------------------------------------------------+
//| Open Buy Trade                                                    |
//+------------------------------------------------------------------+
void OpenBuyTrade(ConfluenceAnalysis &confluence)
{
   // Get ATR signal for stop loss calculation
   ATRSignal atr = analyzer.GetATRSignal();

   double sl_points = InpUseATRStops ? atr.stop_loss_points : InpFixedStopLoss;
   double tp_points = InpUseATRStops ? atr.take_profit_points : InpFixedTakeProfit;

   // Calculate lot size based on risk
   double lot_size = CalculateLotSize(InpRiskPercent, sl_points, _Symbol);

   // Get current price
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   // Calculate SL and TP prices
   double sl_price = NormalizeDouble(ask - (sl_points * point), digits);
   double tp_price = NormalizeDouble(ask + (tp_points * point), digits);

   // Prepare comment
   string comment = StringFormat("%s|Score:%.0f|Conf:%d/%d",
                                 InpTradeComment,
                                 confluence.confluence_score,
                                 confluence.bullish_signals,
                                 4);

   // Open position
   if(trade.Buy(lot_size, _Symbol, ask, sl_price, tp_price, comment))
   {
      Print("✓ BUY Order Opened Successfully");
      Print("  Ticket: ", trade.ResultOrder());
      Print("  Price: ", ask);
      Print("  Lot Size: ", lot_size);
      Print("  SL: ", sl_price, " (", sl_points, " points)");
      Print("  TP: ", tp_price, " (", tp_points, " points)");
      Print("  Confluence Score: ", confluence.confluence_score);
      Print("  Bullish Signals: ", confluence.bullish_signals, "/4");

      positions_opened_today++;
   }
   else
   {
      Print("✗ Failed to open BUY order. Error: ", GetLastError());
      Print("  Return Code: ", trade.ResultRetcode());
      Print("  Return Description: ", trade.ResultRetcodeDescription());
   }
}

//+------------------------------------------------------------------+
//| Open Sell Trade                                                   |
//+------------------------------------------------------------------+
void OpenSellTrade(ConfluenceAnalysis &confluence)
{
   // Get ATR signal for stop loss calculation
   ATRSignal atr = analyzer.GetATRSignal();

   double sl_points = InpUseATRStops ? atr.stop_loss_points : InpFixedStopLoss;
   double tp_points = InpUseATRStops ? atr.take_profit_points : InpFixedTakeProfit;

   // Calculate lot size based on risk
   double lot_size = CalculateLotSize(InpRiskPercent, sl_points, _Symbol);

   // Get current price
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   // Calculate SL and TP prices
   double sl_price = NormalizeDouble(bid + (sl_points * point), digits);
   double tp_price = NormalizeDouble(bid - (tp_points * point), digits);

   // Prepare comment
   string comment = StringFormat("%s|Score:%.0f|Conf:%d/%d",
                                 InpTradeComment,
                                 confluence.confluence_score,
                                 confluence.bearish_signals,
                                 4);

   // Open position
   if(trade.Sell(lot_size, _Symbol, bid, sl_price, tp_price, comment))
   {
      Print("✓ SELL Order Opened Successfully");
      Print("  Ticket: ", trade.ResultOrder());
      Print("  Price: ", bid);
      Print("  Lot Size: ", lot_size);
      Print("  SL: ", sl_price, " (", sl_points, " points)");
      Print("  TP: ", tp_price, " (", tp_points, " points)");
      Print("  Confluence Score: ", confluence.confluence_score);
      Print("  Bearish Signals: ", confluence.bearish_signals, "/4");

      positions_opened_today++;
   }
   else
   {
      Print("✗ Failed to open SELL order. Error: ", GetLastError());
      Print("  Return Code: ", trade.ResultRetcode());
      Print("  Return Description: ", trade.ResultRetcodeDescription());
   }
}

//+------------------------------------------------------------------+
//| Manage open positions (Trailing Stop, Breakeven)                 |
//+------------------------------------------------------------------+
void ManageOpenPositions()
{
   ATRSignal atr = analyzer.GetATRSignal();
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
      {
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
         {
            double position_open_price = PositionGetDouble(POSITION_PRICE_OPEN);
            double position_sl = PositionGetDouble(POSITION_SL);
            double position_tp = PositionGetDouble(POSITION_TP);
            ENUM_POSITION_TYPE position_type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);

            double current_price = (position_type == POSITION_TYPE_BUY) ?
                                   SymbolInfoDouble(_Symbol, SYMBOL_BID) :
                                   SymbolInfoDouble(_Symbol, SYMBOL_ASK);

            double profit_points = 0;
            if(position_type == POSITION_TYPE_BUY)
               profit_points = (current_price - position_open_price) / point;
            else
               profit_points = (position_open_price - current_price) / point;

            bool sl_modified = false;

            // Breakeven logic
            if(InpUseBreakeven && position_sl != position_open_price)
            {
               double breakeven_distance = atr.atr_value * InpBreakevenATR;
               double breakeven_points = breakeven_distance / point;

               if(profit_points >= breakeven_points)
               {
                  double new_sl = position_open_price + (InpBreakevenPoints * point);
                  if(position_type == POSITION_TYPE_SELL)
                     new_sl = position_open_price - (InpBreakevenPoints * point);

                  if(trade.PositionModify(ticket, new_sl, position_tp))
                  {
                     Print("✓ Position moved to breakeven. Ticket: ", ticket);
                     sl_modified = true;
                  }
               }
            }

            // Trailing stop logic
            if(InpUseTrailingStop && !sl_modified)
            {
               double trailing_distance = atr.atr_value * InpTrailingStopATR;
               double trailing_points = trailing_distance / point;

               if(position_type == POSITION_TYPE_BUY)
               {
                  double new_sl = current_price - trailing_distance;
                  if(new_sl > position_sl && new_sl < current_price)
                  {
                     if(trade.PositionModify(ticket, new_sl, position_tp))
                     {
                        Print("✓ Trailing stop updated for BUY. Ticket: ", ticket, " New SL: ", new_sl);
                     }
                  }
               }
               else // SELL
               {
                  double new_sl = current_price + trailing_distance;
                  if((position_sl == 0 || new_sl < position_sl) && new_sl > current_price)
                  {
                     if(trade.PositionModify(ticket, new_sl, position_tp))
                     {
                        Print("✓ Trailing stop updated for SELL. Ticket: ", ticket, " New SL: ", new_sl);
                     }
                  }
               }
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Check if passes all filters                                       |
//+------------------------------------------------------------------+
bool PassesFilters(ConfluenceAnalysis &confluence)
{
   // ADX Filter
   if(InpFilterByADX)
   {
      ADXSignal adx = analyzer.GetADXSignal();
      if(adx.adx_value < InpMinADX)
      {
         //Print("Signal rejected: ADX too low (", adx.adx_value, " < ", InpMinADX, ")");
         return false;
      }
   }

   // Volatility Filter
   if(InpFilterByVolatility)
   {
      ATRSignal atr = analyzer.GetATRSignal();
      if(atr.atr_value > atr.atr_average * InpMaxVolatilityMultiplier)
      {
         Print("Signal rejected: Volatility too high (", atr.atr_value, " > ", atr.atr_average * InpMaxVolatilityMultiplier, ")");
         return false;
      }
   }

   return true;
}

//+------------------------------------------------------------------+
//| Check if within trading hours                                     |
//+------------------------------------------------------------------+
bool IsWithinTradingHours()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);

   if(dt.hour >= InpStartHour && dt.hour < InpEndHour)
      return true;

   return false;
}

//+------------------------------------------------------------------+
//| Calculate total risk from open positions                         |
//+------------------------------------------------------------------+
double CalculateTotalRisk()
{
   double total_risk = 0;
   double account_balance = AccountInfoDouble(ACCOUNT_BALANCE);

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
      {
         if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
            PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
         {
            double position_volume = PositionGetDouble(POSITION_VOLUME);
            double position_open_price = PositionGetDouble(POSITION_PRICE_OPEN);
            double position_sl = PositionGetDouble(POSITION_SL);

            if(position_sl > 0)
            {
               double sl_distance = MathAbs(position_open_price - position_sl);
               double tick_value = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
               double tick_size = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);

               double risk_amount = (sl_distance / tick_size) * tick_value * position_volume;
               double risk_percent = (risk_amount / account_balance) * 100.0;

               total_risk += risk_percent;
            }
         }
      }
   }

   return total_risk;
}

//+------------------------------------------------------------------+
