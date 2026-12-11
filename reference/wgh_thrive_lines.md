# Thrive lines

Draws on the growth chart how far a child's measurement can fall (or
rise) before the change is slower (or faster) than that of a share `p`
of children who started at the same point. For a child measured at age
\\t_0\\ with z-score \\z_0\\, the lower line at age \\t\\ is \$\$r(t_0,
t) z_0 + \Phi^{-1}(p) \sqrt{1 - r(t_0, t)^2},\$\$ converted back to the
reference z-score with the cohort mean and SD and then to the
measurement scale with the reference LMS values (Cole 1997, Book 1
Chapter 6).

## Usage

``` r
wgh_thrive_lines(
  age0,
  z0,
  sex,
  ages,
  r_model,
  cz_model = NULL,
  p = 0.05,
  indicator = "hfa",
  reference = "who"
)
```

## Arguments

- age0, z0:

  Age and z-score of the starting measurement (cohort z-score when
  `cz_model` is given, reference z-score otherwise).

- sex:

  Sex of the child.

- ages:

  Ages at which to draw the lines.

- r_model:

  A
  [`wgh_age_correlation()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_age_correlation.md)
  model.

- cz_model:

  A
  [`wgh_cohort_z_model()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_cohort_z_model.md)
  or `NULL`.

- p:

  Tail probabilities, for example `c(0.05, 0.95)` for a lower and an
  upper line.

- indicator, reference:

  Passed to
  [`wgh_reference()`](https://nhanhocu.github.io/WeGrowHealthR/reference/wgh_reference.md)
  to convert to cm (or kg, or kg/m2).

## Value

A tibble with `age`, `p`, `z_limit` (on the scale of `z0`),
`reference_z` and `value` (measurement scale).

## References

Cole TJ (1997) <doi:10.1016/S0140-6736(05)60886-0>.

## Examples

``` r
g <- wgh_cohort_z(growdat)
rm <- wgh_age_correlation(g)
tl <- wgh_thrive_lines(age0 = 7, z0 = 0.5, sex = "Female", ages = seq(7, 10, by = 0.5),
                       r_model = rm, cz_model = attr(g, "cz_model"))
tl
#> # A tibble: 7 × 5
#>     age     p z_limit reference_z value
#>   <dbl> <dbl>   <dbl>       <dbl> <dbl>
#> 1   7    0.05  0.5          0.882  126.
#> 2   7.5  0.05  0.180        0.776  128.
#> 3   8    0.05  0.0149       0.755  131.
#> 4   8.5  0.05 -0.123        0.723  134.
#> 5   9    0.05 -0.246        0.665  137.
#> 6   9.5  0.05 -0.358        0.579  139.
#> 7  10    0.05 -0.462        0.471  142.
```
