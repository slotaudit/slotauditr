# slotauditr

> **DRAFT for review.** Not published, not on CRAN, not pushed anywhere yet.

Read and replay the open round-by-round data of [SlotAudit](https://slotaudit.com/studies): every paid round of online slots, counted in the studios' official demos, with the RTP each demo states. Base R only, no dependencies.

The source to credit is always the study page, `https://slotaudit.com/studies/<study>`. Data: CC BY 4.0 ([Matzedoon/slotaudit-data](https://github.com/Matzedoon/slotaudit-data)). Amounts are demo credits, not money. A count is one sample, not proof of a game's true return and not a statement about any casino.

## Install

```r
# from GitHub (needs the repository to exist)
remotes::install_github("Matzedoon/slotauditr")
# later, from R-universe: see R-UNIVERSE.md
```

## Use

```r
library(slotauditr)

sa_studies()                                   # the studies, from summary.csv

r <- sa_rounds("big-bass-bonanza-50000-standard-spins", mode = "standard")
r                                              # 50,000 paid rounds; names the study page
sa_stated_rtp("big-bass-bonanza-50000-standard-spins")   # 96.71, what the demo states
sa_return(r)                                   # 91.05%, what the 50,000 rounds paid back
sa_middle_stretch(r, 100)                      # 73.75%: median of the real 100-spin stretches
sa_stretches(r, 100)                           # all 500 stretch returns, sorted
sa_simulate_sessions(r, spins = 100, n = 10000, seed = 1)   # resampled sessions
```

| Function | What it does |
|---|---|
| `sa_studies(source)` | the list of studies (`summary.csv` now; pass `source = "https://slotaudit.com/data/v1/studies.json"` once it is live, needs jsonlite) |
| `sa_rounds(study, mode)` | `rounds.csv`, downloaded once and cached in `tools::R_user_dir("slotauditr", "cache")` |
| `sa_stated_rtp(study)` | the RTP per mode from `manifest.json` (no JSON package needed) |
| `sa_return(rounds)` | paid back ÷ staked, in percent |
| `sa_stretches(rounds, size)`, `sa_middle_stretch(rounds, size)` | the rule of the study pages: consecutive runs of `size` paid rounds of one mode, in the order played, sessions end to end; the median with linear interpolation |
| `sa_simulate_sessions(rounds, spins, n, seed)` | sessions drawn at random from the counted rounds; it cannot produce a round the count did not see |

Where the files come from: the option `slotauditr.data`, then the environment variable `SLOTAUDIT_DATA` (a folder such as a checkout of the data repository, or an https address), then GitHub.

## What was checked

The functions were run in R 4.6.0 under webR (R compiled to WebAssembly, run from Node) against all 13 study-mode combinations of the 8 published studies: the return, the middle 100-spin stretch and the stated RTP equal the Python package's values (differences below 1e-8), the rounded middle stretch equals what the study pages print, and the return equals `observedReturnPercent` of every `analysis.json` to 1e-6. `R CMD check` has **not** been run (no R installation).

Python counterpart: [`python/`](https://github.com/Matzedoon/slotaudit-data/tree/main/python) in the data repository. Simulated sessions use R's random numbers, so they do not match the Python ones for the same seed.

Cite: `citation("slotauditr")`. Licence: MIT (code). Method: https://slotaudit.com/methodology
