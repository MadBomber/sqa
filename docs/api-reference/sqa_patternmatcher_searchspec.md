# 📦 SQA::PatternMatcher::SearchSpec

!!! note "Description"
    What a similarity search compares and how: window length, distance
    metric (:euclidean, :dtw, :correlation) and whether to normalize.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/pattern_matcher.rb:315`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L315)
    
    **Inherits from:** `Data`

## 🔨 Instance Methods

### `#candidate_starts(size)`

Start indices of every historical window in a series of `size`
prices that may be compared with the current pattern. Windows that
overlap the current pattern, or leave fewer than 20 periods of
future data, are excluded.




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:320`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L320)

---

### `#shape(pattern)`

The pattern as compared: normalized to 0-1 when requested




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:325`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L325)

---

### `#distance(pattern_1, pattern_2)`

Distance between two patterns under this spec's metric (lower is closer)




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:330`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L330)

---

## 📝 Attributes

### 👁️ `lookback` <small>read-only</small>

Returns the value of attribute lookback

### 👁️ `metric` <small>read-only</small>

Returns the value of attribute metric

### 👁️ `normalize` <small>read-only</small>

Returns the value of attribute normalize

