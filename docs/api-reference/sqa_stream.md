# 📦 SQA::Stream

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/stream.rb:35`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L35)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.validated_window_size(window_size)`


!!! success "Returns"

    **Type:** `Integer`

    

    +window_size+ when it holds at least MIN_DATA_POINTS

??? info "Source Location"
    [`lib/sqa/stream.rb:138`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L138)

---

## 🔨 Instance Methods

### `#ticker()`

Returns the value of attribute ticker.




??? info "Source Location"
    [`lib/sqa/stream.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L120)

---

### `#window_size()`

Returns the value of attribute window_size.




??? info "Source Location"
    [`lib/sqa/stream.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L120)

---

### `#strategies()`

Returns the value of attribute strategies.




??? info "Source Location"
    [`lib/sqa/stream.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L120)

---

### `#data_buffer()`

Returns the value of attribute data_buffer.




??? info "Source Location"
    [`lib/sqa/stream.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L120)

---

### `#indicator_cache()`

Returns the value of attribute indicator_cache.




??? info "Source Location"
    [`lib/sqa/stream.rb:120`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L120)

---

### `#initialize(ticker:, window_size: = 100, strategies: = [])`


!!! success "Returns"

    **Type:** `Stream`

    

    a new instance of Stream

??? info "Source Location"
    [`lib/sqa/stream.rb:122`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L122)

---

### `#add_strategy(strategy)`

Add a strategy to the stream processor




??? info "Source Location"
    [`lib/sqa/stream.rb:145`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L145)

---

### `#on_signal(&block)`

Register callback for trading signals

Example:
  stream.on_signal do |signal, data|
    puts "#{signal.upcase} at $#{data[:price]}"
  end




??? info "Source Location"
    [`lib/sqa/stream.rb:158`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L158)

---

### `#on_update(&block)`

Register callback for price updates

Example:
  stream.on_update do |data|
    puts "Price updated: $#{data[:price]}"
  end




??? info "Source Location"
    [`lib/sqa/stream.rb:169`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L169)

---

### `#update(price:, volume: = nil, high: = nil, low: = nil, timestamp: = Time.now)`

Update stream with new market data

Required fields: price
Optional fields: volume, high, low, timestamp




??? info "Source Location"
    [`lib/sqa/stream.rb:178`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L178)

---

### `#current_price()`

Get current price




??? info "Source Location"
    [`lib/sqa/stream.rb:193`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L193)

---

### `#recent_prices(count = nil)`

Get recent prices




??? info "Source Location"
    [`lib/sqa/stream.rb:198`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L198)

---

### `#recent_volumes(count = nil)`

Get recent volumes




??? info "Source Location"
    [`lib/sqa/stream.rb:205`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L205)

---

### `#indicator(name, **options)`

Calculate or retrieve cached indicator

Example:
  rsi = stream.indicator(:rsi, period: 14)
  sma = stream.indicator(:sma, period: 20)




??? info "Source Location"
    [`lib/sqa/stream.rb:216`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L216)

---

### `#current_signal()`

Get current trading signal from last strategy execution




??? info "Source Location"
    [`lib/sqa/stream.rb:225`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L225)

---

### `#stats()`

Get statistics about the stream




??? info "Source Location"
    [`lib/sqa/stream.rb:230`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L230)

---

### `#reset()`

Reset the stream (clear all data)




??? info "Source Location"
    [`lib/sqa/stream.rb:248`](https://github.com/madbomber/sqa/blob/main/lib/sqa/stream.rb#L248)

---

## 📝 Attributes

### 👁️ `ticker` <small>read-only</small>

Returns the value of attribute ticker.

### 👁️ `window_size` <small>read-only</small>

Returns the value of attribute window_size.

### 👁️ `strategies` <small>read-only</small>

Returns the value of attribute strategies.

### 👁️ `data_buffer` <small>read-only</small>

Returns the value of attribute data_buffer.

### 👁️ `indicator_cache` <small>read-only</small>

Returns the value of attribute indicator_cache.

