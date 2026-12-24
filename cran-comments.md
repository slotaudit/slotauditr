## Submission

This is a new submission.

## Test environments

* GitHub Actions: macOS (release), Windows (release, devel), Ubuntu (devel, release, oldrel-1)
* GitHub Actions: Ubuntu, R-devel, with CRAN's incoming checks switched on

## R CMD check results

0 errors | 0 warnings | 1 note

* checking CRAN incoming feasibility ... NOTE
  Maintainer: 'Matze Karajanov <matze@slotaudit.com>'
  New submission

## Notes for the reviewer

* 'SlotAudit' is my own project: it counts rounds of online slot games in the studios' free demos and publishes them as open data. The package reads those files. It does not play games, holds no links to casinos and handles no money.
* Internet: only sa_studies(), sa_rounds() and sa_stated_rtp() download files, from the public data repository at GitHub, and only when they are called. If a file is missing or has changed, they give a message and return NULL. Downloads go to the session's temporary directory, unless the user names another folder in an option.
* The examples of those three functions are in \donttest{} because they download. All other examples use a data set in the package. Tests that need the network are skipped on CRAN.
* sa_simulate_sessions() touches .Random.seed only when the user passes `seed`, and then puts the old state back.
* The two data sets are mine and come from the same open data (CC BY 4.0).
