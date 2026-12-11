# Curve matching: predicted quantiles from the most similar children

For each child in `test`, finds the `k` children in `train` whose
matching variables are closest (Euclidean distance after dividing each
variable by `scale`) within the same groups `by`, and returns quantiles
of their outcomes. This is the curve matching benchmark of van Buuren
(2014), used in Book 2 Chapters 15 and 16 alongside the adaptive chart
and the conditional SDS gain.

## Usage

``` r
wgh_curve_match(
  train,
  test,
  outcome,
  match_on,
  k = 50,
  scale = NULL,
  taus = c(0.05, 0.25, 0.5, 0.75, 0.95),
  by = NULL
)
```

## Arguments

- train, test:

  Data frames.

- outcome:

  Outcome column in `train`.

- match_on:

  Columns to match on.

- k:

  Number of matched children.

- scale:

  Named numeric vector of divisors for `match_on`. By default the SD of
  each variable in `train`.

- taus:

  Quantiles to return.

- by:

  Grouping columns that must agree exactly (for example
  `c("sex", "target_age")`).

## Value

A matrix with one row per `test` row and one column per quantile (named
`q0.050` and so on), ready for
[`wgh_score()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_score.md).

## References

van Buuren S (2014) <doi:10.1159/000365398>.

## Examples

``` r
tr <- data.frame(sex = "Male", haz6 = rnorm(400), age6 = runif(400, 5.5, 6.5))
tr$haz12 <- 0.8 * tr$haz6 + rnorm(400, 0, 0.5)
te <- data.frame(sex = "Male", haz6 = c(-1, 0, 1.5), age6 = 6)
wgh_curve_match(tr, te, "haz12", c("haz6", "age6"), k = 50, by = "sex")
#>          q0.050     q0.250      q0.500     q0.750    q0.950
#> [1,] -1.5398414 -1.0276199 -0.58278072 -0.1690283 0.2888967
#> [2,] -0.9985874 -0.3230461 -0.07287383  0.3679097 0.8965810
#> [3,]  0.1271246  0.5476346  0.92015991  1.3536851 1.5580035
```
