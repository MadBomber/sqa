# 🔧 SQA::Lab::Signals

!!! note "Description"
    Signal builders: bars in, one target weight per bar out.
    
    A signal function must be PURE and causal -- the weight for bar t may use
    bars 0..t only -- and must not shift its output: the engine applies the
    next-open fill lag itself. nil means "keep the previous weight".
    Indicator math comes from sqa-tai (SQAI); only position logic lives here.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/signals.rb:14`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L14)

## 🏭 Class Methods

### `.sma_cross(bars, fast:, slow:)`

Long while the fast SMA is above the slow SMA, otherwise flat.




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:21`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L21)

---

### `.rsi_reversion(bars, entry:, exit:, period: = 14)`

Mean reversion: go long when RSI drops below `entry`, flat once it recovers above `exit`.




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:32`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L32)

---

### `.breakout(bars, entry:, exit:)`

Channel breakout: long on a close above the prior `entry`-bar high,
flat on a close below the prior `exit`-bar low.




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L39)

---

### `.hysteresis(values, enter:, exit:, direction: = :above, weight: = 1.0)`

A two-threshold latch. `direction: :above` turns on when the value
rises past `enter` and off when it falls below `exit`; `:below` is the
mirror image. Between the thresholds the previous weight is kept.




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:54`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L54)

---

### `.from_strategy(strategy, bars, min_bars: = 30)`

Adapt a classic SQA strategy (.trade(vector) -> :buy / :sell / :hold)
to a position series: :buy = fully long, :sell = flat, :hold = keep.
Each bar sees only the prices up to and including itself.




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:67`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L67)

---

### `.weight_for(action)`




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:76`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L76)

---

### `.indicator(bars)`

Run a TA-Lib style indicator and left-pad its (shorter) output with nil
so index i lines up with bar i. Too little data yields all nil.




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:80`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L80)

---

### `.prior_extreme(values, window, pick)`

Highest high / lowest low of the `window` bars BEFORE each bar.




??? info "Source Location"
    [`lib/sqa/lab/signals.rb:88`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/signals.rb#L88)

---

## 📝 Attributes

