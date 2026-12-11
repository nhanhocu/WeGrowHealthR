# Age bands for piecewise-constant transition rates

A multistate model with rates that change at age cut points needs enough
observed moves of every type in every band. Starting from pre-specified
cut points, the band with the fewest moves of any type (in any group) is
merged with its smaller neighbour until every band has at least
`min_moves` upward and downward moves from each state, in every group.
The rule is fixed in advance and every merge is logged. In the
weight-status transitions study a threshold of 100 merged ages 11 to 18
years into one band and failed the model checks, while 30 kept all
bands.

## Usage

``` r
wgh_msm_age_bands(x, cuts = c(7, 9, 11, 13, 15), min_moves = 30, by = "sex")
```

## Arguments

- x:

  Data with `id`, `age` and `state` (and the `by` columns).

- cuts:

  Pre-specified cut points (years).

- min_moves:

  Smallest number of moves of each type per band and group.

- by:

  Groups that must each meet the rule (default `"sex"`).

## Value

A list with the final `cuts`, the `counts` of moves by band and group,
and the `log` of merges.

## Examples

``` r
ws <- wgh_weight_states(growdat[growdat$age >= 5, ])
gate <- wgh_msm_age_bands(ws, cuts = c(7, 9, 11, 13, 15), min_moves = 10)
gate$cuts
#> [1] 7
gate$log
#> # A tibble: 5 × 2
#>   cuts             band_min         
#>   <chr>            <chr>            
#> 1 7, 9, 11, 13, 15 10, 1, 4, 1, 3, 1
#> 2 7, 11, 13, 15    10, 5, 1, 3, 1   
#> 3 7, 11, 15        10, 5, 5, 1      
#> 4 7, 11            10, 5, 6         
#> 5 7                10, 11           
```
