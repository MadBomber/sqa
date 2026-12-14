# Pattern Matcher

Pattern recognition and similarity search for forecasting.

## Find Similar Patterns

```ruby
matcher = SQA::PatternMatcher.new(stock: stock)

# Find historical patterns similar to current
similar = matcher.find_similar(
  lookback: 10,           # 10-period pattern
  num_matches: 5,         # Find 5 best matches
  method: :euclidean      # Distance metric
)

similar.each do |match|
  puts "Distance: #{match[:distance]}"
  puts "Future return: #{(match[:future_return] * 100).round(2)}%"
end
```

The current pattern is the last `lookback` adjusted closes. Patterns are
normalized to a 0-1 range before comparison (`normalize: false` to compare raw
prices). Each match is a Hash with `:start_index`, `:end_index`, `:distance`
(lower is closer), `:pattern`, `:pattern_start_price`, `:pattern_end_price`,
`:future_return` (a fraction, measured over the `lookback` periods after the
match) and `:future_prices`. Returns `[]` with fewer than `lookback * 2` prices.

## Distance Methods

- `:euclidean` - Standard distance (the default)
- `:dtw` - Dynamic Time Warping (handles compression/stretching)
- `:correlation` - Correlation-based similarity (distance is the negated Pearson correlation)

## Forecasting

```ruby
forecast = matcher.forecast(
  lookback: 10,
  forecast_periods: 5,
  num_matches: 10
)

puts "Forecast price: #{forecast[:forecast_price]}"
puts "Expected return: #{(forecast[:forecast_return] * 100).round(2)}%"
puts "95% CI: #{forecast[:confidence_interval_95]}"
```

`forecast` uses Euclidean matching. It averages what happened in the
`forecast_periods` after each match, and also returns `:num_matches`,
`:similar_patterns` and `:current_price`. It returns `nil` when no similar
pattern is found.

## Chart Pattern Detection

```ruby
# Detect double top/bottom
patterns = matcher.detect_chart_pattern(:double_top)
patterns = matcher.detect_chart_pattern(:double_bottom)

# Detect head & shoulders
patterns = matcher.detect_chart_pattern(:head_and_shoulders)

# Detect triangles (over the last 60 bars)
patterns = matcher.detect_chart_pattern(:triangle)

patterns.each do |pattern|
  puts pattern[:type]
end
```

Each type returns its own keys (indices are positions in the price array);
an unknown type returns `[]`:

- `:double_top` - `peak1_index`, `peak2_index`, `peak_price`, `valley_price`, `strength`
- `:double_bottom` - `valley1_index`, `valley2_index`, `valley_price`, `peak_price`, `strength`
- `:head_and_shoulders` - `left_shoulder`, `head`, `right_shoulder` (indices), `neckline`
- `:triangle` - `type: :symmetrical_triangle`, `apex`

## Pattern Clustering

```ruby
# Group similar patterns with k-means
clusters = matcher.cluster_patterns(
  pattern_length: 10,
  num_clusters: 5
)

clusters.each_with_index do |cluster, i|
  puts "Cluster #{i}: #{cluster.size} patterns"
  puts "  First starts at index #{cluster.first[:start_index]}"
end
```

Each cluster is an Array of Hashes with `:start_index`, `:pattern`
(normalized) and `:raw_pattern`. Empty clusters are dropped, and the starting
centroids are random, so results vary between runs.

## Pattern Quality

```ruby
matcher.pattern_quality(stock.df["adj_close_price"].to_a.last(20))
# => { trend: -0.049, volatility: 0.012, smoothness: 0.449, strength: 0.443 }
```
