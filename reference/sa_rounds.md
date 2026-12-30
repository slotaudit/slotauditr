# Read the rounds of a study

Reads `rounds.csv` of a study: one row per paid round, in the order
played. The file is read from a local checkout of the data repository
when the option `slotauditr.data` or the environment variable
`SLOTAUDIT_DATA` names one, otherwise downloaded from GitHub, once per R
session (see
[slotauditr-package](https://slotaudit.github.io/slotauditr/reference/slotauditr-package.md)
to keep downloads longer).

## Usage

``` r
sa_rounds(study, mode = NULL, refresh = FALSE)
```

## Arguments

- study:

  The study folder name, as in the `study` column of
  [`sa_studies()`](https://slotaudit.github.io/slotauditr/reference/sa_studies.md).
  A slot that was counted twice has its second count under
  `"<study>/repeat"`.

- mode:

  Optional: only the rounds of this mode (`"standard"`, `"ante"`,
  `"bonus_buy"`, `"super_bonus_buy"`, and on The Dog House Megaways its
  two bonus buys at one price, `"bonus_buy_raining_wilds"` and
  `"bonus_buy_sticky_wilds"`).

- refresh:

  Download again, even if this session already did.

## Value

A data frame of class `sa_rounds` with the columns `mode`, `session`,
`round`, `debit_credits` (what the round cost), `return_credits` (what
it paid back, free spins included) and `free_spin_steps`. Demo credits,
not money. The study is kept in the attribute `"study"`. If the file
cannot be downloaded or read, a message says why and the result is
`NULL`.

## Details

Source: `https://slotaudit.com/studies/<study>`. Data CC BY 4.0. One
study comes with the package:
[`big_bass_bonanza`](https://slotaudit.github.io/slotauditr/reference/big_bass_bonanza.md).

## Examples

``` r
# \donttest{
r <- sa_rounds("wild-west-gold-50000-spins-1000-bonus-buys", mode = "bonus_buy")
if (!is.null(r)) sa_return(r)
#> Return of the counted rounds: 97.13%
#> 1000 paid rounds
#> Source: https://slotaudit.com/studies/wild-west-gold-50000-spins-1000-bonus-buys (data CC BY 4.0, demo credits, not money)
# }
```
