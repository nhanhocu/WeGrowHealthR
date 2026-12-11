# Confirmed states: remove single-visit changes

A change of state that is reversed at the next visit is most often
measurement noise near a cut point. This rule resets such one-visit
changes to the previous state and drops a final change that cannot be
confirmed by a later visit, then keeps children with at least two
visits. Requiring the same state at two consecutive visits is easy to
apply to routine records and gave estimates close to a hidden Markov
model in the weight-status transitions study.

## Usage

``` r
wgh_confirm_states(x)
```

## Arguments

- x:

  Data with `id`, `age` and `state`.

## Value

`x` with confirmed `state` (and `weight_state` when present). Attribute
`"confirmation"` counts the reset and dropped visits.

## Examples

``` r
ws <- wgh_weight_states(growdat[growdat$age >= 5, ])
cs <- wgh_confirm_states(ws)
attr(cs, "confirmation")
#> # A tibble: 1 × 4
#>   visits_reset final_changes_dropped children visits
#>          <int>                 <int>    <int>  <int>
#> 1          144                   163     1581   5456
```
