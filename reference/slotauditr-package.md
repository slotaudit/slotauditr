# slotauditr: read and replay the open slot round data of SlotAudit

Loads the round-by-round results that SlotAudit counted in the studios'
official demos, the RTP each demo states, and computes the return, the
median 100-spin stretch and simulated sessions from the counted rounds.

## Details

The source to credit is always the study page,
`https://slotaudit.com/studies/<study>`. The data are licensed CC BY
4.0. Amounts are demo credits, not money. A count is one sample, not
proof of a game's true return and not a statement about any casino.

Where the files are read from, in this order: the option
`slotauditr.data`, the environment variable `SLOTAUDIT_DATA` (a folder,
for example a checkout of <https://github.com/slotaudit/slotaudit-data>,
or an https address), then the repository on GitHub. Downloads are kept
for the R session only; set the option `slotauditr.cache` to a folder of
your own to keep them longer. If a file on the web is missing or has
changed, the functions that read it say so in a message and return
`NULL`.

Two data sets need no connection:
[`big_bass_bonanza`](https://slotaudit.github.io/slotauditr/reference/big_bass_bonanza.md)
(one study, 50,000 counted spins) and
[`slot_studies`](https://slotaudit.github.io/slotauditr/reference/slot_studies.md)
(all studies of release 1.7.0, one row per way of playing).

## See also

Useful links:

- <https://slotaudit.com/studies>

- <https://github.com/slotaudit/slotauditr>

- Report bugs at <https://github.com/slotaudit/slotauditr/issues>

## Author

**Maintainer**: Matze Karajanov <matze@slotaudit.com>
([ORCID](https://orcid.org/0009-0004-4790-4717)) \[copyright holder\]

Authors:

- Matze Karajanov <matze@slotaudit.com>
  ([ORCID](https://orcid.org/0009-0004-4790-4717)) \[copyright holder\]
