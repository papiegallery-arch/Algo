// XAUUSD_Sell_EA.mq5 - Professional Expert Advisor

// Import necessary libraries
#include <Trade.mqh>
#include <MovingAverages.mqh> // Custom Moving Averages scripts

input double RiskPercentage = 1.0; // Risk percentage for position sizing
input double DailyProfitLimit = 100; // Daily profit limit
input double DailyLossLimit = -50; // Daily loss limit
input int Slippage = 3; // Slippage limit

double lotSize;
int orderTicket;
date lastTradeDate;
double dailyProfit = 0;
double dailyLoss = 0;
bool breakevenSet = false;

// Initialization
int OnInit() {
    Print("Initializing XAUUSD_Sell_EA...");
    return INIT_SUCCEEDED;
}

// Main function
void OnTick() {
    if (CheckDailyLimits()) {
        double rsi = iRSI(NULL, 0, 14, PRICE_CLOSE);
        double ema = iMA(NULL, 0, 50, 0, MODE_EMA, PRICE_CLOSE);
        double sma = iMA(NULL, 0, 200, 0, MODE_SMA, PRICE_CLOSE);
        double adx = iADX(NULL, 0, 14, PRICE_CLOSE);
        double atr = iATR(NULL, 0, 14);

        if (rsi > 70 && Close[0] > ema && adx > 25) { // Entry conditions
            ExecuteTrade();
        }
    }
    ManageOpenTrades();
}

// Function to check daily profit and loss limits
bool CheckDailyLimits() {
    // Calculate daily profit/loss
    double currentProfit = 0;
    for (int i = OrdersTotal() - 1; i >= 0; i--) {
        if (OrderSelect(i, SELECT_BY_POS)) {
            if (OrderType() == OP_SELL && OrderSymbol() == "XAUUSD") {
                currentProfit += OrderProfit() + OrderSwap() + OrderCommission();
            }
        }
    }
    dailyProfit += currentProfit;
    return (dailyProfit <= DailyProfitLimit && dailyLoss >= DailyLossLimit);
}

// Function to execute trade
void ExecuteTrade() {
    lotSize = CalculateLotSize();
    orderTicket = OrderSend("XAUUSD", OP_SELL, lotSize, Bid, Slippage, 0, 0, "XAUUSD_Sell_EA", 0, 0, clrRed);

    if (orderTicket > 0) {
        Print("Trade executed: Ticket No: ", orderTicket);
    } else {
        Print("Error executing trade: ", GetLastError());
    }
}

// Function to manage open trades
void ManageOpenTrades() {
    for (int i = OrdersTotal() - 1; i >= 0; i--) {
        if (OrderSelect(i, SELECT_BY_POS)) {
            if (OrderType() == OP_SELL && OrderSymbol() == "XAUUSD") {
                ManageTrailingStop();
            }
        }
    }
}

// Function for trailing stop management
void ManageTrailingStop() {
    double breakevenLevel = OrderOpenPrice() + (Bid - OrderOpenPrice()) * 0.5;
    if (OrderProfit() > 0 && !breakevenSet) {
        if (Bid < breakevenLevel) {
            OrderModify(OrderTicket(), OrderOpenPrice(), breakevenLevel, 0, 0, clrBlue);
            breakevenSet = true;
            Print("Breakeven set at: ", breakevenLevel);
        }
    }
}

// Function to calculate lot size based on account risk
double CalculateLotSize() {
    double accountRisk = AccountBalance() * (RiskPercentage / 100);
    double lotSize = accountRisk / (100 * 10); // Adjust according to stop loss
    return NormalizeDouble(lotSize, 2);
}
