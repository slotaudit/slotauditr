# The RTP the demo states

Reads `manifest.json` of the study and returns the RTP in percent that
the studio's demo states for each mode
(`measurement.rtp.percentByMode`). The few fields needed are read with
base R, so no JSON package is required. Where the demo states no RTP per
mode (The Dog House, for example), the vector is empty and a message
says that the studio's own figure, where it gives one, is in
[`sa_studies()`](https://slotaudit.github.io/slotauditr/reference/sa_studies.md),
with `stated_rtp_source` `"studio"`.

## Usage

``` r
sa_stated_rtp(study, refresh = FALSE)
```

## Arguments

- study:

  The study folder name, as in the `study` column of
  [`sa_studies()`](https://slotaudit.github.io/slotauditr/reference/sa_studies.md).
  A slot that was counted twice has its second count under
  `"<study>/repeat"`.

- refresh:

  Download again, even if this session already did.

## Value

A named numeric vector, one value per mode, in percent; empty where the
demo states none. If the file cannot be downloaded or read, a message
says why and the result is `NULL`.

## Details

Source: `https://slotaudit.com/studies/<study>`.

## Examples

``` r
# \donttest{
sa_stated_rtp("big-bass-bonanza-50000-standard-spins")
#> standard 
#>    96.71 
# }
```
