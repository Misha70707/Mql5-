//+------------------------------------------------------------------+
//|                                                TrendPowerLib.mqh |
//|                                         Multi-Indicator Library  |
//|                                     For Trend Power Trading System|
//+------------------------------------------------------------------+
#property copyright "Misha70707"
#property link      "https://github.com/Misha70707/Mql5-"
#property version   "1.00"
#property strict

//+------------------------------------------------------------------+
//| Signal Strength Enumeration                                       |
//+------------------------------------------------------------------+
enum ENUM_SIGNAL_STRENGTH
{
   SIGNAL_STRONG_SELL = -2,    // Strong Sell Signal
   SIGNAL_SELL = -1,            // Sell Signal
   SIGNAL_NEUTRAL = 0,          // Neutral / No Signal
   SIGNAL_BUY = 1,              // Buy Signal
   SIGNAL_STRONG_BUY = 2        // Strong Buy Signal
};

//+------------------------------------------------------------------+
//| Market Condition Enumeration                                      |
//+------------------------------------------------------------------+
enum ENUM_MARKET_CONDITION
{
   MARKET_RANGING = 0,          // Ranging / Sideways Market
   MARKET_WEAK_TREND = 1,       // Weak Trend
   MARKET_STRONG_TREND = 2      // Strong Trending Market
};

//+------------------------------------------------------------------+
//| Ichimoku Signal Structure                                         |
//+------------------------------------------------------------------+
struct IchimokuSignal
{
   double tenkan_sen;           // Conversion Line
   double kijun_sen;            // Base Line
   double senkou_span_a;        // Leading Span A
   double senkou_span_b;        // Leading Span B
   double chikou_span;          // Lagging Span
   bool price_above_cloud;      // Price above cloud (bullish)
   bool price_below_cloud;      // Price below cloud (bearish)
   bool price_in_cloud;         // Price in cloud (neutral)
   bool tk_cross_bullish;       // Tenkan-Kijun bullish cross
   bool tk_cross_bearish;       // Tenkan-Kijun bearish cross
   bool cloud_bullish;          // Cloud is bullish (Span A > Span B)
   int signal;                  // Overall signal (-2 to +2)
};

//+------------------------------------------------------------------+
//| Alligator Signal Structure                                        |
//+------------------------------------------------------------------+
struct AlligatorSignal
{
   double jaw;                  // Alligator Jaw (Blue line - 13 SMA)
   double teeth;                // Alligator Teeth (Red line - 8 SMA)
   double lips;                 // Alligator Lips (Green line - 5 SMA)
   bool is_sleeping;            // Lines intertwined (ranging)
   bool is_eating;              // Lines separated (trending)
   bool bullish_alignment;      // Lips > Teeth > Jaw (uptrend)
   bool bearish_alignment;      // Lips < Teeth < Jaw (downtrend)
   int signal;                  // Overall signal (-2 to +2)
};

//+------------------------------------------------------------------+
//| ADX Signal Structure                                              |
//+------------------------------------------------------------------+
struct ADXSignal
{
   double adx_value;            // ADX Main Line
   double plus_di;              // +DI Line
   double minus_di;             // -DI Line
   bool strong_trend;           // ADX > 25 (strong trend)
   bool weak_trend;             // ADX 20-25 (developing trend)
   bool ranging;                // ADX < 20 (ranging market)
   bool bullish;                // +DI > -DI
   bool bearish;                // -DI > +DI
   int market_condition;        // 0=ranging, 1=weak, 2=strong
   int signal;                  // Overall signal (-2 to +2)
};

//+------------------------------------------------------------------+
//| RSI Signal Structure                                              |
//+------------------------------------------------------------------+
struct RSISignal
{
   double rsi_value;            // RSI Value (0-100)
   bool overbought;             // RSI > 70
   bool oversold;               // RSI < 30
   bool bullish_zone;           // RSI 50-70 (bullish momentum)
   bool bearish_zone;           // RSI 30-50 (bearish momentum)
   bool divergence_bullish;     // Bullish divergence detected
   bool divergence_bearish;     // Bearish divergence detected
   int signal;                  // Overall signal (-2 to +2)
};

//+------------------------------------------------------------------+
//| ATR Signal Structure                                              |
//+------------------------------------------------------------------+
struct ATRSignal
{
   double atr_value;            // Current ATR value
   double atr_average;          // Average ATR (for comparison)
   bool high_volatility;        // ATR > Average (higher volatility)
   bool low_volatility;         // ATR < Average (lower volatility)
   double stop_loss_points;     // Recommended SL in points
   double take_profit_points;   // Recommended TP in points
};

//+------------------------------------------------------------------+
//| Confluence Analysis Structure                                     |
//+------------------------------------------------------------------+
struct ConfluenceAnalysis
{
   int total_signals;           // Total number of signals analyzed
   int bullish_signals;         // Number of bullish signals
   int bearish_signals;         // Number of bearish signals
   int neutral_signals;         // Number of neutral signals
   double confluence_score;     // Score from -100 to +100
   ENUM_SIGNAL_STRENGTH final_signal; // Final trading signal
   bool trade_allowed;          // Is trade allowed based on confluence?
   string signal_text;          // Human-readable signal description
};

//+------------------------------------------------------------------+
//| Class: CTrendPowerAnalyzer                                        |
//| Main class for multi-indicator analysis                          |
//+------------------------------------------------------------------+
class CTrendPowerAnalyzer
{
private:
   // Indicator handles
   int m_ichimoku_handle;
   int m_alligator_handle;
   int m_adx_handle;
   int m_rsi_handle;
   int m_atr_handle;

   // Indicator parameters
   int m_rsi_period;
   int m_atr_period;
   int m_adx_period;

   // Buffers for calculations
   double m_price_buffer[];

   // Symbol and timeframe
   string m_symbol;
   ENUM_TIMEFRAMES m_timeframe;

public:
   // Constructor
   CTrendPowerAnalyzer(string symbol, ENUM_TIMEFRAMES timeframe);

   // Destructor
   ~CTrendPowerAnalyzer();

   // Initialize indicators
   bool Init(int rsi_period=14, int atr_period=14, int adx_period=14);

   // Get individual indicator signals
   IchimokuSignal GetIchimokuSignal();
   AlligatorSignal GetAlligatorSignal();
   ADXSignal GetADXSignal();
   RSISignal GetRSISignal();
   ATRSignal GetATRSignal();

   // Get confluence analysis
   ConfluenceAnalysis GetConfluenceAnalysis(int min_confluence=3);

   // Helper functions
   string SignalToString(ENUM_SIGNAL_STRENGTH signal);
   color SignalToColor(ENUM_SIGNAL_STRENGTH signal);

   // Cleanup
   void Deinit();
};

//+------------------------------------------------------------------+
//| Constructor                                                       |
//+------------------------------------------------------------------+
CTrendPowerAnalyzer::CTrendPowerAnalyzer(string symbol, ENUM_TIMEFRAMES timeframe)
{
   m_symbol = (symbol == "" || symbol == NULL) ? _Symbol : symbol;
   m_timeframe = (timeframe == PERIOD_CURRENT) ? _Period : timeframe;

   m_ichimoku_handle = INVALID_HANDLE;
   m_alligator_handle = INVALID_HANDLE;
   m_adx_handle = INVALID_HANDLE;
   m_rsi_handle = INVALID_HANDLE;
   m_atr_handle = INVALID_HANDLE;

   ArraySetAsSeries(m_price_buffer, true);
}

//+------------------------------------------------------------------+
//| Destructor                                                        |
//+------------------------------------------------------------------+
CTrendPowerAnalyzer::~CTrendPowerAnalyzer()
{
   Deinit();
}

//+------------------------------------------------------------------+
//| Initialize all indicators                                         |
//+------------------------------------------------------------------+
bool CTrendPowerAnalyzer::Init(int rsi_period=14, int atr_period=14, int adx_period=14)
{
   m_rsi_period = rsi_period;
   m_atr_period = atr_period;
   m_adx_period = adx_period;

   // Initialize Ichimoku (default: 9, 26, 52)
   m_ichimoku_handle = iIchimoku(m_symbol, m_timeframe, 9, 26, 52);
   if(m_ichimoku_handle == INVALID_HANDLE)
   {
      Print("Failed to create Ichimoku indicator handle. Error: ", GetLastError());
      return false;
   }

   // Initialize Alligator (default: 13, 8, 8, 5, 5, 3)
   m_alligator_handle = iAlligator(m_symbol, m_timeframe, 13, 8, 8, 5, 5, 3, MODE_SMMA, PRICE_MEDIAN);
   if(m_alligator_handle == INVALID_HANDLE)
   {
      Print("Failed to create Alligator indicator handle. Error: ", GetLastError());
      return false;
   }

   // Initialize ADX
   m_adx_handle = iADX(m_symbol, m_timeframe, m_adx_period);
   if(m_adx_handle == INVALID_HANDLE)
   {
      Print("Failed to create ADX indicator handle. Error: ", GetLastError());
      return false;
   }

   // Initialize RSI
   m_rsi_handle = iRSI(m_symbol, m_timeframe, m_rsi_period, PRICE_CLOSE);
   if(m_rsi_handle == INVALID_HANDLE)
   {
      Print("Failed to create RSI indicator handle. Error: ", GetLastError());
      return false;
   }

   // Initialize ATR
   m_atr_handle = iATR(m_symbol, m_timeframe, m_atr_period);
   if(m_atr_handle == INVALID_HANDLE)
   {
      Print("Failed to create ATR indicator handle. Error: ", GetLastError());
      return false;
   }

   Print("All indicators initialized successfully for ", m_symbol, " on ", EnumToString(m_timeframe));
   return true;
}

//+------------------------------------------------------------------+
//| Get Ichimoku signal                                               |
//+------------------------------------------------------------------+
IchimokuSignal CTrendPowerAnalyzer::GetIchimokuSignal()
{
   IchimokuSignal signal;

   // Initialize structure
   signal.tenkan_sen = 0;
   signal.kijun_sen = 0;
   signal.senkou_span_a = 0;
   signal.senkou_span_b = 0;
   signal.chikou_span = 0;
   signal.price_above_cloud = false;
   signal.price_below_cloud = false;
   signal.price_in_cloud = false;
   signal.tk_cross_bullish = false;
   signal.tk_cross_bearish = false;
   signal.cloud_bullish = false;
   signal.signal = 0;

   if(m_ichimoku_handle == INVALID_HANDLE) return signal;

   double tenkan[], kijun[], spanA[], spanB[], chikou[];
   ArraySetAsSeries(tenkan, true);
   ArraySetAsSeries(kijun, true);
   ArraySetAsSeries(spanA, true);
   ArraySetAsSeries(spanB, true);
   ArraySetAsSeries(chikou, true);

   // Copy indicator data
   if(CopyBuffer(m_ichimoku_handle, 0, 0, 3, tenkan) <= 0) return signal;
   if(CopyBuffer(m_ichimoku_handle, 1, 0, 3, kijun) <= 0) return signal;
   if(CopyBuffer(m_ichimoku_handle, 2, 0, 3, spanA) <= 0) return signal;
   if(CopyBuffer(m_ichimoku_handle, 3, 0, 3, spanB) <= 0) return signal;
   if(CopyBuffer(m_ichimoku_handle, 4, 0, 3, chikou) <= 0) return signal;

   // Get current price
   double close[];
   ArraySetAsSeries(close, true);
   if(CopyClose(m_symbol, m_timeframe, 0, 3, close) <= 0) return signal;

   // Fill structure
   signal.tenkan_sen = tenkan[0];
   signal.kijun_sen = kijun[0];
   signal.senkou_span_a = spanA[0];
   signal.senkou_span_b = spanB[0];
   signal.chikou_span = chikou[0];

   // Cloud analysis
   double cloud_top = MathMax(spanA[0], spanB[0]);
   double cloud_bottom = MathMin(spanA[0], spanB[0]);

   signal.price_above_cloud = (close[0] > cloud_top);
   signal.price_below_cloud = (close[0] < cloud_bottom);
   signal.price_in_cloud = (!signal.price_above_cloud && !signal.price_below_cloud);
   signal.cloud_bullish = (spanA[0] > spanB[0]);

   // TK Cross detection
   if(tenkan[0] > kijun[0] && tenkan[1] <= kijun[1])
      signal.tk_cross_bullish = true;
   if(tenkan[0] < kijun[0] && tenkan[1] >= kijun[1])
      signal.tk_cross_bearish = true;

   // Generate signal
   int score = 0;

   if(signal.price_above_cloud) score += 2;
   else if(signal.price_below_cloud) score -= 2;

   if(signal.cloud_bullish) score += 1;
   else score -= 1;

   if(signal.tk_cross_bullish) score += 2;
   else if(signal.tk_cross_bearish) score -= 2;
   else if(tenkan[0] > kijun[0]) score += 1;
   else if(tenkan[0] < kijun[0]) score -= 1;

   // Normalize to -2 to +2
   if(score >= 4) signal.signal = 2;
   else if(score >= 2) signal.signal = 1;
   else if(score <= -4) signal.signal = -2;
   else if(score <= -2) signal.signal = -1;
   else signal.signal = 0;

   return signal;
}

//+------------------------------------------------------------------+
//| Get Alligator signal                                              |
//+------------------------------------------------------------------+
AlligatorSignal CTrendPowerAnalyzer::GetAlligatorSignal()
{
   AlligatorSignal signal;

   // Initialize
   signal.jaw = 0;
   signal.teeth = 0;
   signal.lips = 0;
   signal.is_sleeping = false;
   signal.is_eating = false;
   signal.bullish_alignment = false;
   signal.bearish_alignment = false;
   signal.signal = 0;

   if(m_alligator_handle == INVALID_HANDLE) return signal;

   double jaw[], teeth[], lips[];
   ArraySetAsSeries(jaw, true);
   ArraySetAsSeries(teeth, true);
   ArraySetAsSeries(lips, true);

   // Copy data
   if(CopyBuffer(m_alligator_handle, 0, 0, 2, jaw) <= 0) return signal;
   if(CopyBuffer(m_alligator_handle, 1, 0, 2, teeth) <= 0) return signal;
   if(CopyBuffer(m_alligator_handle, 2, 0, 2, lips) <= 0) return signal;

   signal.jaw = jaw[0];
   signal.teeth = teeth[0];
   signal.lips = lips[0];

   // Check alignment
   signal.bullish_alignment = (lips[0] > teeth[0] && teeth[0] > jaw[0]);
   signal.bearish_alignment = (lips[0] < teeth[0] && teeth[0] < jaw[0]);

   // Check if sleeping (lines intertwined - use threshold)
   double max_val = MathMax(MathMax(jaw[0], teeth[0]), lips[0]);
   double min_val = MathMin(MathMin(jaw[0], teeth[0]), lips[0]);
   double range = max_val - min_val;
   double avg = (max_val + min_val) / 2.0;
   double threshold = avg * 0.001; // 0.1% threshold

   signal.is_sleeping = (range < threshold);
   signal.is_eating = !signal.is_sleeping;

   // Generate signal
   if(signal.bullish_alignment && signal.is_eating)
      signal.signal = 2;
   else if(signal.bullish_alignment)
      signal.signal = 1;
   else if(signal.bearish_alignment && signal.is_eating)
      signal.signal = -2;
   else if(signal.bearish_alignment)
      signal.signal = -1;
   else
      signal.signal = 0;

   return signal;
}

//+------------------------------------------------------------------+
//| Get ADX signal                                                    |
//+------------------------------------------------------------------+
ADXSignal CTrendPowerAnalyzer::GetADXSignal()
{
   ADXSignal signal;

   // Initialize
   signal.adx_value = 0;
   signal.plus_di = 0;
   signal.minus_di = 0;
   signal.strong_trend = false;
   signal.weak_trend = false;
   signal.ranging = false;
   signal.bullish = false;
   signal.bearish = false;
   signal.market_condition = 0;
   signal.signal = 0;

   if(m_adx_handle == INVALID_HANDLE) return signal;

   double adx[], plus_di[], minus_di[];
   ArraySetAsSeries(adx, true);
   ArraySetAsSeries(plus_di, true);
   ArraySetAsSeries(minus_di, true);

   // Copy data
   if(CopyBuffer(m_adx_handle, 0, 0, 2, adx) <= 0) return signal;
   if(CopyBuffer(m_adx_handle, 1, 0, 2, plus_di) <= 0) return signal;
   if(CopyBuffer(m_adx_handle, 2, 0, 2, minus_di) <= 0) return signal;

   signal.adx_value = adx[0];
   signal.plus_di = plus_di[0];
   signal.minus_di = minus_di[0];

   // Classify market condition
   if(signal.adx_value > 25)
   {
      signal.strong_trend = true;
      signal.market_condition = 2;
   }
   else if(signal.adx_value > 20)
   {
      signal.weak_trend = true;
      signal.market_condition = 1;
   }
   else
   {
      signal.ranging = true;
      signal.market_condition = 0;
   }

   // Direction
   signal.bullish = (signal.plus_di > signal.minus_di);
   signal.bearish = (signal.minus_di > signal.plus_di);

   // Generate signal
   if(signal.strong_trend && signal.bullish)
      signal.signal = 2;
   else if(signal.weak_trend && signal.bullish)
      signal.signal = 1;
   else if(signal.strong_trend && signal.bearish)
      signal.signal = -2;
   else if(signal.weak_trend && signal.bearish)
      signal.signal = -1;
   else
      signal.signal = 0;

   return signal;
}

//+------------------------------------------------------------------+
//| Get RSI signal                                                    |
//+------------------------------------------------------------------+
RSISignal CTrendPowerAnalyzer::GetRSISignal()
{
   RSISignal signal;

   // Initialize
   signal.rsi_value = 50;
   signal.overbought = false;
   signal.oversold = false;
   signal.bullish_zone = false;
   signal.bearish_zone = false;
   signal.divergence_bullish = false;
   signal.divergence_bearish = false;
   signal.signal = 0;

   if(m_rsi_handle == INVALID_HANDLE) return signal;

   double rsi[];
   ArraySetAsSeries(rsi, true);

   // Copy data
   if(CopyBuffer(m_rsi_handle, 0, 0, 3, rsi) <= 0) return signal;

   signal.rsi_value = rsi[0];

   // Classify zones
   signal.overbought = (signal.rsi_value > 70);
   signal.oversold = (signal.rsi_value < 30);
   signal.bullish_zone = (signal.rsi_value >= 50 && signal.rsi_value <= 70);
   signal.bearish_zone = (signal.rsi_value >= 30 && signal.rsi_value < 50);

   // Simple divergence detection (basic version)
   // For full divergence, we'd need price data and more history
   double close[];
   ArraySetAsSeries(close, true);
   if(CopyClose(m_symbol, m_timeframe, 0, 3, close) > 0)
   {
      // Bullish divergence: price makes lower low, RSI makes higher low
      if(close[0] < close[2] && rsi[0] > rsi[2])
         signal.divergence_bullish = true;

      // Bearish divergence: price makes higher high, RSI makes lower high
      if(close[0] > close[2] && rsi[0] < rsi[2])
         signal.divergence_bearish = true;
   }

   // Generate signal
   if(signal.oversold || signal.divergence_bullish)
      signal.signal = 2;
   else if(signal.bullish_zone)
      signal.signal = 1;
   else if(signal.overbought || signal.divergence_bearish)
      signal.signal = -2;
   else if(signal.bearish_zone)
      signal.signal = -1;
   else
      signal.signal = 0;

   return signal;
}

//+------------------------------------------------------------------+
//| Get ATR signal (for volatility and risk management)              |
//+------------------------------------------------------------------+
ATRSignal CTrendPowerAnalyzer::GetATRSignal()
{
   ATRSignal signal;

   // Initialize
   signal.atr_value = 0;
   signal.atr_average = 0;
   signal.high_volatility = false;
   signal.low_volatility = false;
   signal.stop_loss_points = 0;
   signal.take_profit_points = 0;

   if(m_atr_handle == INVALID_HANDLE) return signal;

   double atr[];
   ArraySetAsSeries(atr, true);

   // Copy data (get more for average calculation)
   if(CopyBuffer(m_atr_handle, 0, 0, 20, atr) <= 0) return signal;

   signal.atr_value = atr[0];

   // Calculate average ATR
   double sum = 0;
   for(int i = 0; i < 20; i++)
      sum += atr[i];
   signal.atr_average = sum / 20.0;

   // Volatility classification
   signal.high_volatility = (signal.atr_value > signal.atr_average * 1.2);
   signal.low_volatility = (signal.atr_value < signal.atr_average * 0.8);

   // Calculate stop loss and take profit in points
   double point_value = SymbolInfoDouble(m_symbol, SYMBOL_POINT);

   // Stop Loss: 2x ATR
   signal.stop_loss_points = (signal.atr_value * 2.0) / point_value;

   // Take Profit: 3x ATR (1.5:1 reward/risk)
   signal.take_profit_points = (signal.atr_value * 3.0) / point_value;

   return signal;
}

//+------------------------------------------------------------------+
//| Get confluence analysis from all indicators                      |
//+------------------------------------------------------------------+
ConfluenceAnalysis CTrendPowerAnalyzer::GetConfluenceAnalysis(int min_confluence=3)
{
   ConfluenceAnalysis analysis;

   // Initialize
   analysis.total_signals = 5; // Ichimoku, Alligator, ADX, RSI, ATR
   analysis.bullish_signals = 0;
   analysis.bearish_signals = 0;
   analysis.neutral_signals = 0;
   analysis.confluence_score = 0;
   analysis.final_signal = SIGNAL_NEUTRAL;
   analysis.trade_allowed = false;
   analysis.signal_text = "Analyzing...";

   // Get all signals
   IchimokuSignal ichimoku = GetIchimokuSignal();
   AlligatorSignal alligator = GetAlligatorSignal();
   ADXSignal adx = GetADXSignal();
   RSISignal rsi = GetRSISignal();

   // Count signals
   int signals[5] = {ichimoku.signal, alligator.signal, adx.signal, rsi.signal, 0};

   for(int i = 0; i < 4; i++) // Only count first 4 (ATR is for risk management)
   {
      if(signals[i] > 0) analysis.bullish_signals++;
      else if(signals[i] < 0) analysis.bearish_signals++;
      else analysis.neutral_signals++;

      analysis.confluence_score += signals[i] * 20; // Each signal contributes -40 to +40
   }

   // Normalize score to -100 to +100
   if(analysis.confluence_score > 100) analysis.confluence_score = 100;
   if(analysis.confluence_score < -100) analysis.confluence_score = -100;

   // Determine final signal
   if(analysis.bullish_signals >= min_confluence && analysis.bearish_signals == 0)
   {
      if(analysis.confluence_score >= 60)
         analysis.final_signal = SIGNAL_STRONG_BUY;
      else
         analysis.final_signal = SIGNAL_BUY;

      analysis.trade_allowed = true;
   }
   else if(analysis.bearish_signals >= min_confluence && analysis.bullish_signals == 0)
   {
      if(analysis.confluence_score <= -60)
         analysis.final_signal = SIGNAL_STRONG_SELL;
      else
         analysis.final_signal = SIGNAL_SELL;

      analysis.trade_allowed = true;
   }
   else
   {
      analysis.final_signal = SIGNAL_NEUTRAL;
      analysis.trade_allowed = false;
   }

   // Generate text
   analysis.signal_text = StringFormat("Confluence: %d Bull, %d Bear, %d Neutral | Score: %.0f",
                                       analysis.bullish_signals,
                                       analysis.bearish_signals,
                                       analysis.neutral_signals,
                                       analysis.confluence_score);

   return analysis;
}

//+------------------------------------------------------------------+
//| Convert signal enum to string                                     |
//+------------------------------------------------------------------+
string CTrendPowerAnalyzer::SignalToString(ENUM_SIGNAL_STRENGTH signal)
{
   switch(signal)
   {
      case SIGNAL_STRONG_BUY:  return "STRONG BUY";
      case SIGNAL_BUY:         return "BUY";
      case SIGNAL_NEUTRAL:     return "NEUTRAL";
      case SIGNAL_SELL:        return "SELL";
      case SIGNAL_STRONG_SELL: return "STRONG SELL";
      default:                 return "UNKNOWN";
   }
}

//+------------------------------------------------------------------+
//| Convert signal enum to color                                      |
//+------------------------------------------------------------------+
color CTrendPowerAnalyzer::SignalToColor(ENUM_SIGNAL_STRENGTH signal)
{
   switch(signal)
   {
      case SIGNAL_STRONG_BUY:  return clrLime;
      case SIGNAL_BUY:         return clrGreen;
      case SIGNAL_NEUTRAL:     return clrGray;
      case SIGNAL_SELL:        return clrOrange;
      case SIGNAL_STRONG_SELL: return clrRed;
      default:                 return clrWhite;
   }
}

//+------------------------------------------------------------------+
//| Cleanup                                                           |
//+------------------------------------------------------------------+
void CTrendPowerAnalyzer::Deinit()
{
   if(m_ichimoku_handle != INVALID_HANDLE) IndicatorRelease(m_ichimoku_handle);
   if(m_alligator_handle != INVALID_HANDLE) IndicatorRelease(m_alligator_handle);
   if(m_adx_handle != INVALID_HANDLE) IndicatorRelease(m_adx_handle);
   if(m_rsi_handle != INVALID_HANDLE) IndicatorRelease(m_rsi_handle);
   if(m_atr_handle != INVALID_HANDLE) IndicatorRelease(m_atr_handle);

   m_ichimoku_handle = INVALID_HANDLE;
   m_alligator_handle = INVALID_HANDLE;
   m_adx_handle = INVALID_HANDLE;
   m_rsi_handle = INVALID_HANDLE;
   m_atr_handle = INVALID_HANDLE;
}

//+------------------------------------------------------------------+
//| Position Management Helper Functions                              |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Calculate lot size based on risk percentage                       |
//+------------------------------------------------------------------+
double CalculateLotSize(double risk_percentage, double stop_loss_points, string symbol="")
{
   if(symbol == "" || symbol == NULL) symbol = _Symbol;

   double account_balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double risk_amount = account_balance * (risk_percentage / 100.0);

   double tick_value = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
   double tick_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
   double point = SymbolInfoDouble(symbol, SYMBOL_POINT);

   double lot_size = 0;
   if(stop_loss_points > 0)
   {
      lot_size = risk_amount / (stop_loss_points * point / tick_size * tick_value);
   }

   // Normalize lot size
   double min_lot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
   double max_lot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
   double lot_step = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);

   lot_size = MathFloor(lot_size / lot_step) * lot_step;

   if(lot_size < min_lot) lot_size = min_lot;
   if(lot_size > max_lot) lot_size = max_lot;

   return lot_size;
}

//+------------------------------------------------------------------+
//| Count open positions for symbol                                   |
//+------------------------------------------------------------------+
int CountPositions(string symbol="", int magic_number=-1)
{
   if(symbol == "" || symbol == NULL) symbol = _Symbol;

   int count = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
      {
         if(PositionGetString(POSITION_SYMBOL) == symbol)
         {
            if(magic_number < 0 || PositionGetInteger(POSITION_MAGIC) == magic_number)
               count++;
         }
      }
   }

   return count;
}

//+------------------------------------------------------------------+
//| Close all positions for symbol                                    |
//+------------------------------------------------------------------+
bool CloseAllPositions(string symbol="", int magic_number=-1)
{
   if(symbol == "" || symbol == NULL) symbol = _Symbol;

   bool result = true;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0)
      {
         if(PositionGetString(POSITION_SYMBOL) == symbol)
         {
            if(magic_number < 0 || PositionGetInteger(POSITION_MAGIC) == magic_number)
            {
               MqlTradeRequest request;
               MqlTradeResult response;

               ZeroMemory(request);
               ZeroMemory(response);

               request.action = TRADE_ACTION_DEAL;
               request.position = ticket;
               request.symbol = symbol;
               request.volume = PositionGetDouble(POSITION_VOLUME);
               request.type = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
               request.price = (request.type == ORDER_TYPE_SELL) ? SymbolInfoDouble(symbol, SYMBOL_BID) : SymbolInfoDouble(symbol, SYMBOL_ASK);
               request.deviation = 10;

               if(!OrderSend(request, response))
               {
                  Print("Failed to close position ", ticket, ". Error: ", GetLastError());
                  result = false;
               }
            }
         }
      }
   }

   return result;
}

//+------------------------------------------------------------------+
