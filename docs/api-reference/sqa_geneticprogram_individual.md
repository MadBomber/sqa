# 📦 SQA::GeneticProgram::Individual

!!! note "Description"
    Represents an individual trading strategy with specific parameters

!!! abstract "Source Information"
    **Defined in:** [`lib/sqa/gp.rb:39`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L39)
    
    **Inherits from:** `Object`

## 🔨 Instance Methods

### `#genes()`

Returns the value of attribute genes.




??? info "Source Location"
    [`lib/sqa/gp.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L40)

---

### `#genes=(value)`

Sets the attribute genes

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute genes to. |


??? info "Source Location"
    [`lib/sqa/gp.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L40)

---

### `#fitness()`

Returns the value of attribute fitness.




??? info "Source Location"
    [`lib/sqa/gp.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L40)

---

### `#fitness=(value)`

Sets the attribute fitness

!!! info "Parameters"

    | Name | Type | Description |
    |------|------|-------------|
    | `value` | `Any` | the value to set the attribute fitness to. |


??? info "Source Location"
    [`lib/sqa/gp.rb:40`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L40)

---

### `#initialize(genes: = {}, fitness: = nil)`


!!! success "Returns"

    **Type:** `Individual`

    

    a new instance of Individual

??? info "Source Location"
    [`lib/sqa/gp.rb:42`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L42)

---

### `#clone()`




??? info "Source Location"
    [`lib/sqa/gp.rb:47`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L47)

---

### `#to_s()`




??? info "Source Location"
    [`lib/sqa/gp.rb:51`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L51)

---

### `#evaluate(evaluator)`

Score this individual with +evaluator+ (a callable taking the genes
hash) unless it already has a fitness. A failing evaluation scores
-Infinity so the individual is bred out.




??? info "Source Location"
    [`lib/sqa/gp.rb:58`](https://github.com/madbomber/sqa/blob/main/lib/sqa/gp.rb#L58)

---

## 📝 Attributes

### 🔄 `genes` <small>read/write</small>

Returns the value of attribute genes.

### 🔄 `fitness` <small>read/write</small>

Returns the value of attribute fitness.

