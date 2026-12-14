# 🔧 SQA::Lab::Report

!!! note "Description"
    Renders an Evaluation as Markdown.
    
    Reporting rules, borrowed because they stop a report from flattering its
    subject: the FIRST sentence compares the strategy with buy-and-hold; a
    missing number is printed as "n/a", never as 0; numbers are reported as
    computed; and the limits of the analysis are stated in the report itself.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/report.rb:12`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L12)

## 🏭 Class Methods

### `.markdown(evaluation)`

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `evaluation` | `Evaluation` |  |
!!! success "Returns"

    **Type:** `String`

    

??? info "Source Location"
    [`lib/sqa/lab/report.rb:26`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L26)

---

### `.validation_sections(evaluation)`

Validation, walk-forward, execution-sensitivity and regime sections.




??? info "Source Location"
    [`lib/sqa/lab/report.rb:33`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L33)

---

### `.summary(evaluation)`


!!! success "Returns"

    **Type:** `Hash`

    

    headline numbers for JSON / tool output

??? info "Source Location"
    [`lib/sqa/lab/report.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L39)

---

### `.backtest_summary(test)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:45`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L45)

---

### `.validation_summary(evaluation)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L51)

---

### `.stats_hash(stats)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:59`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L59)

---

### `.header(evaluation)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:64`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L64)

---

### `.period(bars)`

"first to last (n bars)"




??? info "Source Location"
    [`lib/sqa/lab/report.rb:71`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L71)

---

### `.params(evaluation)`

"fast=20, slow=60"




??? info "Source Location"
    [`lib/sqa/lab/report.rb:77`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L77)

---

### `.headline(test)`

The benchmark comparison always comes first.




??? info "Source Location"
    [`lib/sqa/lab/report.rb:82`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L82)

---

### `.verdict_section(evaluation)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:91`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L91)

---

### `.performance(test)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:96`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L96)

---

### `.trades(test)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:105`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L105)

---

### `.validation(evaluation)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:114`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L114)

---

### `.scan_rows(scan, current)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:123`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L123)

---

### `.walk_forward(result)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:130`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L130)

---

### `.sensitivity(result)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:144`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L144)

---

### `.regimes(buckets)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:153`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L153)

---

### `.notes(list)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:163`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L163)

---

### `.table(headings, rows)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:167`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L167)

---

### `.pct(value, digits = 1)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:172`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L172)

---

### `.num(value, digits = 2)`




??? info "Source Location"
    [`lib/sqa/lab/report.rb:176`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/report.rb#L176)

---

## 📝 Attributes

