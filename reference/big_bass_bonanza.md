# 50,000 counted spins of Big Bass Bonanza

Every round of the study
<https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins>:
50,000 standard spins of the slot Big Bass Bonanza (Pragmatic Play),
played in the studio's official demo in December 2026 at 0.10 demo
credits a spin, in 53 sessions. The demo states a return to player (RTP)
of 96.71 percent.

## Usage

``` r
big_bass_bonanza
```

## Format

A data frame of class `sa_rounds` with 50,000 rows, one per paid round,
in the order played within each session, and 6 columns:

- mode:

  The way of playing; `"standard"` in every row.

- session:

  Number of the playing session, 1 to 53.

- round:

  Place of the round in its session, starting at 1.

- debit_credits:

  What the round cost, in demo credits.

- return_credits:

  What the round paid back in all, free spins included, in demo credits.

- free_spin_steps:

  Free spins the round contained; 0 means none.

## Source

Karajanov M (2026). SlotAudit data, version 1.7.0. Zenodo.
[doi:10.5281/zenodo.25420147](https://doi.org/10.5281/zenodo.25420147)

## Details

Demo credits, not money. The rounds are one sample: they do not prove
the game's true return and say nothing about any casino. Data CC BY 4.0:
credit SlotAudit and link the study page above. The same rounds are
returned by `sa_rounds("big-bass-bonanza-50000-standard-spins")`.

## Examples

``` r
sa_return(big_bass_bonanza)
#> Return of the counted rounds: 91.05%
#> 50000 paid rounds
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)

# The middle spin pays nothing; the average one pays back 91 percent of its cost.
times <- big_bass_bonanza$return_credits / big_bass_bonanza$debit_credits
summary(times)
#>     Min.  1st Qu.   Median     Mean  3rd Qu.     Max. 
#>   0.0000   0.0000   0.0000   0.9105   0.0000 303.5000 
```
