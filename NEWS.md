# slotauditr 0.2.1

* A slot that was counted twice has its second count under `<study>/repeat`: `sa_studies()` lists it in rows of its own, and `sa_rounds()` and `sa_stated_rtp()` read it. The two counts are never added up or averaged.

# slotauditr 0.2.0

* Two data sets come with the package and need no connection: `big_bass_bonanza`, one study of 50,000 counted spins, and `slot_studies`, the 23 studies of release 1.7.0 of the data.
* New article, `vignette("fifty-thousand-spins")`: what those spins paid, and how much of it hangs on a few of them.
* When a file on the web is missing or has changed, `sa_studies()`, `sa_rounds()` and `sa_stated_rtp()` say so and return `NULL`; they used to stop with an error.
* Downloads are kept for the R session only, so a new session reads the list of studies as it is that day. Set the option `slotauditr.cache` to a folder of your own to keep them longer. (Version 0.1 kept them in `tools::R_user_dir("slotauditr", "cache")`; you can delete that folder.)
* `sa_middle_stretch()` names the figure on the study page only for runs of 100 rounds, the only size the page prints.

# slotauditr 0.1.1

* Repairs two errors in 0.1.0: `sa_studies()` can read the list of studies that slotaudit.com serves (`https://slotaudit.com/data/v1/studies.json`), and `sa_stated_rtp()` returns an empty vector with a message, not an error, for a study whose demo states no RTP per mode.
