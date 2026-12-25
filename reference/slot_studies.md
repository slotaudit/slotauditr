# The 23 studies of release 1.7.0

What the studio states and what the counted rounds paid back, for each
of the 62 ways of playing in the 23 studies that SlotAudit had published
on 24 December 2026: 1,878,000 counted rounds of slots by Pragmatic
Play.
[`sa_studies()`](https://slotaudit.github.io/slotauditr/reference/sa_studies.md)
reads the list as it is today.

## Usage

``` r
slot_studies
```

## Format

A data frame of class `sa_studies` with 62 rows, one per study and way
of playing, and the 15 columns described at
[`sa_studies()`](https://slotaudit.github.io/slotauditr/reference/sa_studies.md).
Dashes in the names of the games are written as hyphens.

## Source

Karajanov M (2026). SlotAudit data, version 1.7.0. Zenodo.
[doi:10.5281/zenodo.25420147](https://doi.org/10.5281/zenodo.25420147)

## Details

The 95 percent ranges (`observed_return_ci95_low` and
`observed_return_ci95_high`) come from drawing whole sessions again at
random. The studio states an RTP for 57 of the 62 ways. Demo credits,
not money. Data CC BY 4.0: credit SlotAudit and link the study page in
the column `study_page`.

## Examples

``` r
# How often does the 95 percent range of a count hold the stated RTP?
with(slot_studies, table(stated_rtp_percent >= observed_return_ci95_low &
                         stated_rtp_percent <= observed_return_ci95_high))
#> 
#> FALSE  TRUE 
#>    11    46 
```
