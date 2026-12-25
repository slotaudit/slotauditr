# Return of each run of consecutive rounds

Cuts the rounds of one mode, in the order played with sessions end to
end, into consecutive runs of `size` paid rounds (a last, shorter run is
dropped) and returns each run's return in percent of its cost, sorted.

## Usage

``` r
sa_stretches(rounds, size = 100)
```

## Arguments

- rounds:

  Rounds of one mode from
  [`sa_rounds()`](https://slotaudit.github.io/slotauditr/reference/sa_rounds.md).

- size:

  Rounds per run; 100 is the stretch of the study pages.

## Value

A sorted numeric vector of class `sa_stretches`.

## Details

Source: `https://slotaudit.com/studies/<study>`.

## Examples

``` r
s <- sa_stretches(big_bass_bonanza, size = 100)
s
#> Returns of 500 consecutive runs of 100 paid rounds (mode standard), percent of cost
#> min 6.0 | 5% 16.0 | median 73.8 | 95% 228.6 | max 427.5
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)

# The share of 100-spin stretches that paid back more than they cost.
mean(s > 100)
#> [1] 0.344
```
