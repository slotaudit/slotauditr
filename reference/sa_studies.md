# List the studies

Reads the list of studies, one row per study and mode, with the RTP the
demo states, what the sample paid back and the middle 100-spin stretch.

## Usage

``` r
sa_studies(source = NULL, refresh = FALSE)
```

## Arguments

- source:

  Where the list comes from: a path or address of `summary.csv` of the
  data repository. The default is the `summary.csv` next to the data
  (see the package help for where that is).
  `"https://slotaudit.com/data/v1/studies.json"` reads the list
  slotaudit.com itself serves; a `.json` source needs the jsonlite
  package.

- refresh:

  Download again, even if this session already did.

## Value

A data frame of class `sa_studies` with the columns of `summary.csv`:
`study`, `game`, `studio`, `published`, `mode`, `paid_rounds`,
`sessions`, `cost_per_round_credits`, `stated_rtp_percent`,
`stated_rtp_source` (`game`: the demo states it; `studio`: the studio's
own game page, where the demo states none for the mode; both `NA` where
no figure is stated for the mode, as for the two bonus buys of The Dog
House Megaways), `observed_return_percent`, `observed_return_ci95_low`,
`observed_return_ci95_high`, `middle_100_spin_return_percent`,
`study_page`. A slot that was counted twice has its second count in rows
of its own, with `study` ending in `/repeat`; the two are never added up
or averaged. The list slotaudit.com serves has no sessions and no cost
per round (both `NA`), gives the stated RTP only where the demo states
it, and has the middle stretch in whole percent, as the study page
prints it. If the list cannot be downloaded or read, a message says why
and the result is `NULL`.

## Details

Source: <https://slotaudit.com/studies>. Data CC BY 4.0. The list of
release 1.7.0 comes with the package:
[`slot_studies`](https://slotaudit.github.io/slotauditr/reference/slot_studies.md).

## Examples

``` r
# \donttest{
studies <- sa_studies()
# }
```
