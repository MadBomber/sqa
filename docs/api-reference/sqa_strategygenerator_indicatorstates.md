# 🔧 SQA::StrategyGenerator::IndicatorStates

!!! note "Description"
    Classifies indicator values into discrete states. TA-Lib pads the
    warmup period (and out-of-range indices) with nil; an indicator with
    a nil value contributes no state.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy_generator.rb:415`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L415)

## 🏭 Class Methods

### `.at(idx, cache, series, config)`

All indicator states at idx. series holds :prices and :volumes.




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:417`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L417)

---

### `.oscillator_states(idx, cache, config)`

RSI, MACD and stochastic states at idx




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:422`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L422)

---

### `.price_states(idx, cache, series, config)`

SMA cross, Bollinger, EMA and volume states at idx




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:431`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L431)

---

### `.zone(value, zone_config)`

:oversold / :overbought / :neutral against the config's thresholds




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:443`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L443)

---

### `.crossover(macd_prev, signal_prev, macd_curr, signal_curr)`

:bullish / :bearish when MACD crosses its signal line, else :none




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:451`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L451)

---

### `.rsi(rsi_series, idx, rsi_config)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:458`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L458)

---

### `.macd(macd_line, macd_signal, idx)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:465`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L465)

---

### `.stoch(stoch_k_series, idx, stoch_config)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:478`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L478)

---

### `.sma_cross(short_series, long_series, idx)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:485`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L485)

---

### `.bb_position(cache, idx, price)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:495`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L495)

---

### `.band_position(price, upper, lower)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:503`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L503)

---

### `.price_vs_ema(ema_series, idx, price)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:510`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L510)

---

### `.volume(volumes, idx, vol_config)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:517`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L517)

---

### `.volume_level(current_volume, avg_volume, threshold)`




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:524`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L524)

---

### `.vector_zone(vector, attribute, zone_config)`

Zone of the latest value of a live vector attribute (:rsi, :stoch_k)




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:532`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L532)

---

### `.vector_crossover(vector)`

MACD crossover state of a live vector's [macd_line, signal_line]




??? info "Source Location"
    [`lib/sqa/strategy_generator.rb:540`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy_generator.rb#L540)

---

## 📝 Attributes

