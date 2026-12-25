# What rounds paid back, in percent of what they cost

`100 * sum(return_credits) / sum(debit_credits)`. Pass the rounds of one
mode to compare with the RTP the demo states for that mode.

## Usage

``` r
sa_return(rounds)
```

## Arguments

- rounds:

  Rounds from
  [`sa_rounds()`](https://slotaudit.github.io/slotauditr/reference/sa_rounds.md).

## Value

A number of class `sa_figure` (use
[`as.numeric()`](https://rdrr.io/r/base/numeric.html) for the bare
value); printing it names the study page.

## Details

Source: `https://slotaudit.com/studies/<study>`. A count is one sample,
not proof of a game's true return.

## Examples

``` r
sa_return(big_bass_bonanza)
#> Return of the counted rounds: 91.05%
#> 50000 paid rounds
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)

# The bare number, for one session.
as.numeric(sa_return(subset(big_bass_bonanza, session == 1)))
#> [1] 96.35
```
