//+------------------------------------------------------------------+
//|                                         TrendPowerDashboard.mq5 |
//|                                    Multi-Indicator Confluence    |
//|                                           Dashboard Indicator    |
//+------------------------------------------------------------------+
#property copyright "Misha70707"
#property link      "https://github.com/Misha70707/Mql5-"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots 0

// Include our library
#include <../Include/TrendPowerLib.mqh>

//--- Input parameters
input group "=== Display Settings ==="
input int InpXOffset = 20;                    // X Offset from corner
input int InpYOffset = 30;                    // Y Offset from corner
input ENUM_BASE_CORNER InpCorner = CORNER_LEFT_UPPER;  // Dashboard Corner
input int InpFontSize = 10;                   // Font Size
input color InpBackgroundColor = C'20,20,30'; // Background Color
input color InpTextColor = clrWhite;          // Text Color
input bool InpShowDetails = true;             // Show Detailed Info

input group "=== Indicator Settings ==="
input int InpRSIPeriod = 14;                  // RSI Period
input int InpATRPeriod = 14;                  // ATR Period
input int InpADXPeriod = 14;                  // ADX Period
input int InpMinConfluence = 3;               // Minimum Confluence for Trade

input group "=== Update Settings ==="
input bool InpUpdateOnTick = true;            // Update on Every Tick
input int InpUpdateSeconds = 5;               // Update Interval (if not on tick)

//--- Global variables
CTrendPowerAnalyzer *analyzer;
datetime last_update_time = 0;
string panel_name = "TrendPowerPanel";
int panel_width = 450;
int panel_height = 520;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   // Create analyzer
   analyzer = new CTrendPowerAnalyzer(_Symbol, _Period);

   if(!analyzer.Init(InpRSIPeriod, InpATRPeriod, InpADXPeriod))
   {
      Print("Failed to initialize TrendPowerAnalyzer");
      delete analyzer;
      return INIT_FAILED;
   }

   // Create dashboard panel
   CreateDashboard();

   Print("Trend Power Dashboard initialized successfully");
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   // Delete analyzer
   if(analyzer != NULL)
   {
      delete analyzer;
      analyzer = NULL;
   }

   // Delete all dashboard objects
   DeleteDashboard();

   Print("Trend Power Dashboard deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const int begin,
                const double &price[])
{
   // Update dashboard
   if(InpUpdateOnTick || (TimeCurrent() - last_update_time >= InpUpdateSeconds))
   {
      UpdateDashboard();
      last_update_time = TimeCurrent();
   }

   return rates_total;
}

//+------------------------------------------------------------------+
//| Chart event handler                                               |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   // Handle chart events if needed (e.g., button clicks)
}

//+------------------------------------------------------------------+
//| Create dashboard visual objects                                   |
//+------------------------------------------------------------------+
void CreateDashboard()
{
   // Create background panel
   CreateRectLabel(panel_name + "_Background", InpXOffset, InpYOffset, panel_width, panel_height, InpBackgroundColor, InpCorner);

   // Create title
   CreateLabel(panel_name + "_Title", "TREND POWER CONFLUENCE", InpXOffset + 10, InpYOffset + 10, 12, clrWhite, InpCorner);

   // Create separator line
   CreateRectLabel(panel_name + "_Line1", InpXOffset + 10, InpYOffset + 35, panel_width - 20, 2, clrDarkSlateGray, InpCorner);

   // Symbol and Timeframe
   CreateLabel(panel_name + "_Symbol", _Symbol + " | " + EnumToString(_Period), InpXOffset + 10, InpYOffset + 45, InpFontSize, clrSilver, InpCorner);

   // Confluence section
   int y_pos = InpYOffset + 70;
   CreateLabel(panel_name + "_ConfluenceTitle", "CONFLUENCE ANALYSIS", InpXOffset + 10, y_pos, InpFontSize + 1, clrGold, InpCorner);

   y_pos += 25;
   CreateLabel(panel_name + "_SignalText", "Signal: Calculating...", InpXOffset + 20, y_pos, InpFontSize + 2, clrWhite, InpCorner);

   y_pos += 25;
   CreateLabel(panel_name + "_ScoreText", "Score: 0", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);

   y_pos += 25;
   CreateLabel(panel_name + "_ConfluenceText", "Confluence: 0/4", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);

   // Separator
   y_pos += 30;
   CreateRectLabel(panel_name + "_Line2", InpXOffset + 10, y_pos, panel_width - 20, 1, clrDarkSlateGray, InpCorner);

   // Individual indicators section
   y_pos += 10;
   CreateLabel(panel_name + "_IndicatorsTitle", "INDIVIDUAL INDICATORS", InpXOffset + 10, y_pos, InpFontSize + 1, clrGold, InpCorner);

   // Ichimoku
   y_pos += 25;
   CreateLabel(panel_name + "_IchimokuLabel", "Ichimoku Cloud:", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);
   CreateLabel(panel_name + "_IchimokuValue", "...", InpXOffset + 200, y_pos, InpFontSize, clrGray, InpCorner);

   // Alligator
   y_pos += 22;
   CreateLabel(panel_name + "_AlligatorLabel", "Alligator:", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);
   CreateLabel(panel_name + "_AlligatorValue", "...", InpXOffset + 200, y_pos, InpFontSize, clrGray, InpCorner);

   // ADX
   y_pos += 22;
   CreateLabel(panel_name + "_ADXLabel", "ADX:", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);
   CreateLabel(panel_name + "_ADXValue", "...", InpXOffset + 200, y_pos, InpFontSize, clrGray, InpCorner);

   // RSI
   y_pos += 22;
   CreateLabel(panel_name + "_RSILabel", "RSI:", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);
   CreateLabel(panel_name + "_RSIValue", "...", InpXOffset + 200, y_pos, InpFontSize, clrGray, InpCorner);

   // ATR
   y_pos += 22;
   CreateLabel(panel_name + "_ATRLabel", "ATR (Volatility):", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);
   CreateLabel(panel_name + "_ATRValue", "...", InpXOffset + 200, y_pos, InpFontSize, clrGray, InpCorner);

   // Separator
   y_pos += 30;
   CreateRectLabel(panel_name + "_Line3", InpXOffset + 10, y_pos, panel_width - 20, 1, clrDarkSlateGray, InpCorner);

   // Market Condition
   y_pos += 10;
   CreateLabel(panel_name + "_MarketTitle", "MARKET CONDITION", InpXOffset + 10, y_pos, InpFontSize + 1, clrGold, InpCorner);

   y_pos += 25;
   CreateLabel(panel_name + "_MarketCondition", "Analyzing...", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);

   // Risk Management Info
   y_pos += 30;
   CreateLabel(panel_name + "_RiskTitle", "RISK MANAGEMENT", InpXOffset + 10, y_pos, InpFontSize + 1, clrGold, InpCorner);

   y_pos += 25;
   CreateLabel(panel_name + "_SLInfo", "Recommended SL: ...", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);

   y_pos += 22;
   CreateLabel(panel_name + "_TPInfo", "Recommended TP: ...", InpXOffset + 20, y_pos, InpFontSize, clrWhite, InpCorner);

   // Update timestamp
   y_pos += 35;
   CreateLabel(panel_name + "_UpdateTime", "Last Update: " + TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES),
               InpXOffset + 10, y_pos, 8, clrDimGray, InpCorner);

   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Update dashboard with current data                               |
//+------------------------------------------------------------------+
void UpdateDashboard()
{
   if(analyzer == NULL) return;

   // Get all signals
   IchimokuSignal ichimoku = analyzer.GetIchimokuSignal();
   AlligatorSignal alligator = analyzer.GetAlligatorSignal();
   ADXSignal adx = analyzer.GetADXSignal();
   RSISignal rsi = analyzer.GetRSISignal();
   ATRSignal atr = analyzer.GetATRSignal();
   ConfluenceAnalysis confluence = analyzer.GetConfluenceAnalysis(InpMinConfluence);

   // Update main confluence display
   string signal_text = analyzer.SignalToString(confluence.final_signal);
   color signal_color = analyzer.SignalToColor(confluence.final_signal);

   UpdateLabelText(panel_name + "_SignalText", "Signal: " + signal_text);
   UpdateLabelColor(panel_name + "_SignalText", signal_color);

   UpdateLabelText(panel_name + "_ScoreText", StringFormat("Score: %.0f / 100", confluence.confluence_score));

   UpdateLabelText(panel_name + "_ConfluenceText",
                   StringFormat("Confluence: %d Bull | %d Bear | %d Neutral",
                                confluence.bullish_signals,
                                confluence.bearish_signals,
                                confluence.neutral_signals));

   // Update individual indicators
   // Ichimoku
   string ichimoku_text = GetSignalText(ichimoku.signal);
   if(InpShowDetails)
   {
      if(ichimoku.price_above_cloud) ichimoku_text += " (Above Cloud)";
      else if(ichimoku.price_below_cloud) ichimoku_text += " (Below Cloud)";
      else ichimoku_text += " (In Cloud)";
   }
   UpdateLabelText(panel_name + "_IchimokuValue", ichimoku_text);
   UpdateLabelColor(panel_name + "_IchimokuValue", GetSignalColor(ichimoku.signal));

   // Alligator
   string alligator_text = GetSignalText(alligator.signal);
   if(InpShowDetails)
   {
      if(alligator.is_eating) alligator_text += " (Eating)";
      else alligator_text += " (Sleeping)";
   }
   UpdateLabelText(panel_name + "_AlligatorValue", alligator_text);
   UpdateLabelColor(panel_name + "_AlligatorValue", GetSignalColor(alligator.signal));

   // ADX
   string adx_text = GetSignalText(adx.signal);
   if(InpShowDetails)
   {
      adx_text += StringFormat(" (ADX: %.1f)", adx.adx_value);
      if(adx.strong_trend) adx_text += " Strong";
      else if(adx.weak_trend) adx_text += " Weak";
      else adx_text += " Ranging";
   }
   UpdateLabelText(panel_name + "_ADXValue", adx_text);
   UpdateLabelColor(panel_name + "_ADXValue", GetSignalColor(adx.signal));

   // RSI
   string rsi_text = GetSignalText(rsi.signal);
   if(InpShowDetails)
   {
      rsi_text += StringFormat(" (RSI: %.1f)", rsi.rsi_value);
      if(rsi.overbought) rsi_text += " OB";
      else if(rsi.oversold) rsi_text += " OS";
   }
   UpdateLabelText(panel_name + "_RSIValue", rsi_text);
   UpdateLabelColor(panel_name + "_RSIValue", GetSignalColor(rsi.signal));

   // ATR
   string atr_text = StringFormat("%.5f", atr.atr_value);
   if(InpShowDetails)
   {
      if(atr.high_volatility) atr_text += " (High Vol)";
      else if(atr.low_volatility) atr_text += " (Low Vol)";
      else atr_text += " (Normal)";
   }
   UpdateLabelText(panel_name + "_ATRValue", atr_text);
   UpdateLabelColor(panel_name + "_ATRValue", clrCyan);

   // Market condition
   string market_text = "";
   if(adx.strong_trend)
      market_text = "Strong Trend - Good for Trading";
   else if(adx.weak_trend)
      market_text = "Weak Trend - Exercise Caution";
   else
      market_text = "Ranging Market - Avoid Trend Trading";

   UpdateLabelText(panel_name + "_MarketCondition", market_text);
   UpdateLabelColor(panel_name + "_MarketCondition", adx.strong_trend ? clrLime : (adx.weak_trend ? clrYellow : clrOrange));

   // Risk management
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double sl_price = atr.stop_loss_points * point;
   double tp_price = atr.take_profit_points * point;

   UpdateLabelText(panel_name + "_SLInfo",
                   StringFormat("Recommended SL: %.0f points (%.5f)", atr.stop_loss_points, sl_price));

   UpdateLabelText(panel_name + "_TPInfo",
                   StringFormat("Recommended TP: %.0f points (%.5f)", atr.take_profit_points, tp_price));

   // Update timestamp
   UpdateLabelText(panel_name + "_UpdateTime", "Last Update: " + TimeToString(TimeCurrent(), TIME_DATE | TIME_MINUTES));

   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Delete all dashboard objects                                      |
//+------------------------------------------------------------------+
void DeleteDashboard()
{
   // Delete all objects with our panel name prefix
   int total = ObjectsTotal(0);
   for(int i = total - 1; i >= 0; i--)
   {
      string name = ObjectName(0, i);
      if(StringFind(name, panel_name) >= 0)
      {
         ObjectDelete(0, name);
      }
   }

   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Helper function to create a label                                |
//+------------------------------------------------------------------+
void CreateLabel(string name, string text, int x, int y, int font_size, color clr, ENUM_BASE_CORNER corner)
{
   ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, corner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, font_size);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Helper function to create a rectangle label                       |
//+------------------------------------------------------------------+
void CreateRectLabel(string name, int x, int y, int width, int height, color bg_color, ENUM_BASE_CORNER corner)
{
   ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_CORNER, corner);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE, width);
   ObjectSetInteger(0, name, OBJPROP_YSIZE, height);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR, bg_color);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
}

//+------------------------------------------------------------------+
//| Update label text                                                 |
//+------------------------------------------------------------------+
void UpdateLabelText(string name, string text)
{
   if(ObjectFind(0, name) >= 0)
   {
      ObjectSetString(0, name, OBJPROP_TEXT, text);
   }
}

//+------------------------------------------------------------------+
//| Update label color                                                |
//+------------------------------------------------------------------+
void UpdateLabelColor(string name, color clr)
{
   if(ObjectFind(0, name) >= 0)
   {
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   }
}

//+------------------------------------------------------------------+
//| Get signal text from signal value                                |
//+------------------------------------------------------------------+
string GetSignalText(int signal)
{
   switch(signal)
   {
      case 2:  return "STRONG BUY";
      case 1:  return "BUY";
      case 0:  return "NEUTRAL";
      case -1: return "SELL";
      case -2: return "STRONG SELL";
      default: return "UNKNOWN";
   }
}

//+------------------------------------------------------------------+
//| Get signal color from signal value                               |
//+------------------------------------------------------------------+
color GetSignalColor(int signal)
{
   switch(signal)
   {
      case 2:  return clrLime;
      case 1:  return clrGreen;
      case 0:  return clrGray;
      case -1: return clrOrange;
      case -2: return clrRed;
      default: return clrWhite;
   }
}
//+------------------------------------------------------------------+
