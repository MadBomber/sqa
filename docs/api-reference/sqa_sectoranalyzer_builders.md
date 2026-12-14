# 🔧 SQA::SectorAnalyzer::Builders

!!! note "Description"
    Builders for the rules and fact attribute hashes of sector blackboards.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/sector_analyzer.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L51)

## 🏭 Class Methods

### `.pattern_discovered(sector, ticker, pattern, pattern_id)`

Attributes of a :pattern_discovered fact.




??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:55`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L55)

---

### `.sector_pattern(sector, summary)`

Attributes of a :sector_pattern fact from a common-pattern summary.




??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:67`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L67)

---

### `.strength_rule(sector)`

Rule matching a sector's registered stocks with their discovered
patterns (its action is NO_OP_ACTION for now).




??? info "Source Location"
    [`lib/sqa/sector_analyzer.rb:81`](https://github.com/madbomber/sqa/blob/main/lib/sqa/sector_analyzer.rb#L81)

---

## 📝 Attributes

