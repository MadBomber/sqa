# 🔧 SQA::PatternMatcher::PatternMath

!!! note "Description"
    Pure numeric helpers: distances, correlation and summary statistics

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/pattern_matcher.rb:344`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L344)

## 🏭 Class Methods

### `.normalize(pattern)`

Normalize pattern to 0-1 range




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:348`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L348)

---

### `.euclidean_distance(pattern_1, pattern_2)`

Euclidean distance between two patterns




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:360`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L360)

---

### `.dtw_distance(pattern_1, pattern_2)`

Dynamic Time Warping distance

Allows patterns to be stretched in time for better matching. Builds
the DTW matrix one row at a time.




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:372`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L372)

---

### `.dtw_row(previous_row, value, pattern_2)`

Next DTW matrix row for one value of the first pattern, given the
previous row.




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:382`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L382)

---

### `.pearson_correlation(xs, ys)`

Pearson correlation coefficient




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:393`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L393)

---

### `.cross_product_spread(xs, ys, n)`

n * Sum(x*y) - Sum(x) * Sum(y), the covariance term of the Pearson formula




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:408`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L408)

---

### `.sum_of_squares_spread(values, n)`

n * Sum(v^2) - (Sum v)^2, the variance term of the Pearson formula




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:415`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L415)

---

### `.standard_deviation(values)`

Standard deviation




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:422`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L422)

---

### `.trend(pattern)`

Fractional change from the first to the last value




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:433`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L433)

---

### `.returns(pattern)`

Period-over-period fractional returns




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:441`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L441)

---

### `.nearest_index(pattern, centroids)`

Index of the centroid closest (euclidean) to the pattern




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:448`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L448)

---

### `.centroid(cluster, pattern_length)`

Element-wise mean of the cluster members' :pattern over their first
pattern_length values




??? info "Source Location"
    [`lib/sqa/pattern_matcher.rb:457`](https://github.com/madbomber/sqa/blob/main/lib/sqa/pattern_matcher.rb#L457)

---

## 📝 Attributes

