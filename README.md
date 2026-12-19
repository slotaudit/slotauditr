# slotauditr

Not on CRAN: install it from GitHub, as below.

Read and replay the open round-by-round data of [SlotAudit](https://slotaudit.com/studies): every paid round of online slots, counted in the studios' official demos, with the RTP each demo states. Base R only, no dependencies.

The source to credit is always the study page, `https://slotaudit.com/studies/<study>`. Data: CC BY 4.0 ([slotaudit/slotaudit-data](https://github.com/slotaudit/slotaudit-data)). Amounts are demo credits, not money. A count is one sample, not proof of a game's true return and not a statement about any casino.

## Install

```r
# from GitHub (needs the repository to exist)
remotes::install_github("slotaudit/slotauditr")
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

The functions were run in R 4.6.0 under webR (R compiled to WebAssembly, run from Node) against all 13 study-mode combinations of the 8 published studies: the return, the middle 100-spin stretch and the stated RTP equal the Python package's values (differences below 1e-8), the rounded middle stretch equals what the study pages print, and the return equals `observedReturnPercent` of every `analysis.json` to 1e-6. `R CMD check --as-cran` passes on macOS, Windows and three Ubuntu versions in this repository's GitHub Actions.

Python counterpart: [`python/`](https://github.com/slotaudit/slotaudit-data/tree/main/python) in the data repository. Simulated sessions use R's random numbers, so they do not match the Python ones for the same seed.

## Related

- [slotaudit-data](https://github.com/slotaudit/slotaudit-data): every counted round of every study and the casino table (CC BY 4.0)
- [rtp-changelog](https://github.com/slotaudit/rtp-changelog): the dated record of what casinos state, one file per casino
- [slotaudit-mcp](https://github.com/slotaudit/slotaudit-mcp): a read-only MCP server over the same data
- [open-rtp-spec](https://github.com/slotaudit/open-rtp-spec): a draft format in which a casino could publish the RTP version it runs

All of them come from https://slotaudit.com, organisation https://github.com/slotaudit. The counted rounds and summary.csv are also on Kaggle: https://www.kaggle.com/datasets/matzekarajanov/slotaudit-counted-slot-rounds.

## Licence

Code: MIT. Data: CC BY 4.0, credit SlotAudit and link the study page. Method: https://slotaudit.com/methodology

## How to cite

`citation("slotauditr")` gives both: the package (SlotAudit, *slotauditr 0.1.0*, https://github.com/slotaudit/slotauditr, https://doi.org/10.5281/zenodo.25420246) and the study pages on https://slotaudit.com/studies that the data comes from. `CITATION.cff` has the same.
