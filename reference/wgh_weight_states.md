# Weight states from BMI-for-age z-scores

Classifies each visit by cut points on a z-score. The defaults give the
three WHO 2007 states used in the weight-status transitions study: not
overweight (BAZ of +1 or less, thinness included), overweight (above +1
to +2) and obesity (above +2). Add a cut at +3 for severe obesity.

## Usage

``` r
wgh_weight_states(x, var = "baz", cuts = c(1, 2), labels = NULL)
```

## Arguments

- x:

  Growth data.

- var:

  Z-score variable (default `"baz"`).

- cuts:

  Increasing cut points. A value above a cut point moves to the next
  state.

- labels:

  State labels, one more than `cuts`.

## Value

`x` with a factor `weight_state` and its integer code `state`.

## See also

[`wgh_confirm_states()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_confirm_states.md),
[`wgh_msm_age()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_msm_age.md)

## Examples

``` r
ws <- wgh_weight_states(growdat)
table(ws$sex, ws$weight_state)
#>         
#>          Not overweight Overweight Obesity
#>   Male             2714       1042     869
#>   Female           3036        768     234
```
