# Mean Reversion

An idea note: a method to determine whether a stock exhibits mean reversion behavior from a given price series.

SQA does not include such a detector. The related `SQA::Strategy::MR` strategy only reads a precomputed flag: its `trade(vector)` returns `:sell` when `vector.mr` is truthy and `:hold` otherwise, so the caller has to supply `mr`.

Mean Reversion Strategies: Mean reversion strategies aim to capitalize on the tendency of prices to revert to their mean or average value. These strategies involve identifying overextended price movements and taking positions that anticipate a return to the mean.



