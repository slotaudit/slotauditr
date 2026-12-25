# Simulate sessions by resampling the counted rounds

Draws `n` sessions of `spins` rounds each, at random with replacement
from the counted rounds, and returns each session's return in percent of
its stake. It can never produce a round the count did not see: rare top
wins are under-represented in any sample. The random numbers are R's, so
results do not match the Python package's for the same seed.

## Usage

``` r
sa_simulate_sessions(rounds, spins = 100, n = 10000, seed = NULL)
```

## Arguments

- rounds:

  Rounds of one mode from
  [`sa_rounds()`](https://slotaudit.github.io/slotauditr/reference/sa_rounds.md).

- spins:

  Rounds per simulated session.

- n:

  Number of sessions.

- seed:

  Optional seed; the global random state is restored afterwards.

## Value

A sorted numeric vector of class `sa_simulation`.

## Details

Source: `https://slotaudit.com/studies/<study>`.

## Examples

``` r
sa_simulate_sessions(big_bass_bonanza, spins = 200, n = 1000, seed = 1)
#> 1000 simulated sessions of 200 rounds (mode standard), percent of stake
#> 5% 27.2 | median 83.1 | 95% 195.8 | mean 93.9
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)
```
