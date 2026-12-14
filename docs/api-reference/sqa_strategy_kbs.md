# 📦 SQA::Strategy::KBS

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/strategy/kbs_strategy.rb:48`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L48)
    
    **Inherits from:** `Object`

## 🏭 Class Methods

### `.trade(vector)`

Main strategy interface - compatible with SQA::Strategy framework




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:60`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L60)

---

## 🔨 Instance Methods

### `#kb()`

Returns the value of attribute kb.




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L49)

---

### `#default_rules_loaded()`

Returns the value of attribute default_rules_loaded.




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:49`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L49)

---

### `#initialize(load_defaults: = true)`


!!! success "Returns"

    **Type:** `KBS`

    

    a new instance of KBS

??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L51)

---

### `#execute(vector)`

Execute strategy with given market data




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:66`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L66)

---

### `#add_rule(name)`

Add a custom trading rule

Example:
  add_rule :buy_dip do
    on :rsi, { value: ->(v) { v < 30 } }
    on :macd, { signal: :bullish }
    perform { kb.assert(:signal, { action: :buy, confidence: :high }) }
  end

Note: Use `kb.assert` in perform blocks, not just `assert`




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:90`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L90)

---

### `#assert_fact(type, attributes = {})`

Assert a fact into working memory




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:102`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L102)

---

### `#query_facts(type, pattern = {})`

Query facts from working memory




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:107`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L107)

---

### `#print_facts()`

Print current working memory (for debugging)




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:112`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L112)

---

### `#print_rules()`

Print all rules (for debugging)




??? info "Source Location"
    [`lib/sqa/strategy/kbs_strategy.rb:117`](https://github.com/madbomber/sqa/blob/main/lib/sqa/strategy/kbs_strategy.rb#L117)

---

## 📝 Attributes

### 👁️ `kb` <small>read-only</small>

Returns the value of attribute kb.

### 👁️ `default_rules_loaded` <small>read-only</small>

Returns the value of attribute default_rules_loaded.

