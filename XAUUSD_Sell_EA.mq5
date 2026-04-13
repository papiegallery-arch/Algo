#property strict
#property copyright "XAUUSD Sell Expert Advisor"
#property version   "1.00"

input double RiskPercent = 2.0;
input double TakeProfitPips = 50;
input double StopLossPips = 100;
input double LotSize = 0.1;
input int MagicNumber = 12345;

void OnInit()
{
    Print("XAUUSD Sell Expert Advisor initialized");
}

void OnTick()
{
    // Only execute sell orders
    if (CountOpenPositions() == 0)
    {
        if (ShouldSell())
        {
            ExecuteSellOrder();
        }
    }
    else
    {
        ManageOpenPositions();
    }
}

bool ShouldSell()
{
    // Add your sell conditions here
    // Example: RSI > 70, Price above MA, etc.
    return true; // Placeholder
}

void ExecuteSellOrder()
{
    double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
    double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
    double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
    int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
    
    double stopLoss = NormalizeDouble(bid + (StopLossPips * point), digits);
    double takeProfit = NormalizeDouble(bid - (TakeProfitPips * point), digits);
    
    MqlTradeRequest request = {};
    MqlTradeResult result = {};
    
    request.action = TRADE_ACTION_DEAL;
    request.symbol = _Symbol;
    request.volume = LotSize;
    request.type = ORDER_TYPE_SELL;
    request.price = bid;
    request.sl = stopLoss;
    request.tp = takeProfit;
    request.magic = MagicNumber;
    request.comment = "XAUUSD Sell Order";
    
    if (!OrderSend(request, result))
    {
        Print("Error sending sell order: ", result.retcode);
    }
    else
    {
        Print("Sell order executed successfully. Ticket: ", result.order);
    }
}

int CountOpenPositions()
{
    int count = 0;
    for (int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if (PositionSelectByTicket(PositionGetTicket(i)))
        {
            if (PositionGetString(POSITION_SYMBOL) == _Symbol)
            {
                count++;
            }
        }
    }
    return count;
}

void ManageOpenPositions()
{
    // Add position management logic here
    // Check for breakeven, trailing stops, etc.
}

void OnDeinit(const int reason)
{
    Print("XAUUSD Sell Expert Advisor deinitialized");
}