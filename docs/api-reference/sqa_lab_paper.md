# 🔧 SQA::Lab::Paper

!!! note "Description"
    Paper trading with the safety rails a real desk would want. Nothing here
    talks to a broker: fills are simulated at the price you supply.
    
      Audit        -- append-only JSON-lines record of every order attempt
      Guard        -- a kill switch whose EXISTENCE on disk is authoritative
      PaperAccount -- an average-cost ledger that obeys the guard
    
    The asymmetry is deliberate: anything (a script, an LLM agent) may STOP
    trading by tripping the guard, but resuming requires a named human.

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/lab/paper.rb:19`](https://github.com/madbomber/sqa/blob/main/lib/sqa/lab/paper.rb#L19)

## 📝 Attributes

