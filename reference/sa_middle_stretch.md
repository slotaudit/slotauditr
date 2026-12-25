# The middle stretch: what usually happens over 100 spins

The median (linear interpolation) of the returns of consecutive runs of
`size` paid rounds of one mode, in the order played, sessions end to
end. This is the "middle 100-spin stretch" the study pages print,
rounded to whole percent. It sits below the stated RTP for games where a
few big wins carry much of the return.

## Usage

``` r
sa_middle_stretch(rounds, size = 100)
```

## Arguments

- rounds:

  Rounds of one mode from
  [`sa_rounds()`](https://slotaudit.github.io/slotauditr/reference/sa_rounds.md).

- size:

  Rounds per run; 100 is the stretch of the study pages.

## Value

A number of class `sa_figure`; printing it names the study page.

## Details

Source: `https://slotaudit.com/studies/<study>`.

## Examples

``` r
sa_middle_stretch(big_bass_bonanza)
#> Middle 100-spin stretch (median): 73.75%
#> of 500 consecutive runs of 100 paid rounds, mode standard; the study page prints 74%
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)
sa_middle_stretch(big_bass_bonanza, size = 1000)
#> Middle 1000-spin stretch (median): 91.62%
#> of 50 consecutive runs of 1000 paid rounds, mode standard
#> Source: https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins (data CC BY 4.0, demo credits, not money)
```
