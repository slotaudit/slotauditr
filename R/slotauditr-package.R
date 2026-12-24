#' slotauditr: read and replay the open slot round data of SlotAudit
#'
#' Loads the round-by-round results that SlotAudit counted in the studios'
#' official demos, the RTP each demo states, and computes the return, the
#' median 100-spin stretch and simulated sessions from the counted rounds.
#'
#' The source to credit is always the study page,
#' \code{https://slotaudit.com/studies/<study>}. The data are licensed
#' CC BY 4.0. Amounts are demo credits, not money. A count is one sample, not
#' proof of a game's true return and not a statement about any casino.
#'
#' Where the files are read from, in this order: the option
#' \code{slotauditr.data}, the environment variable \code{SLOTAUDIT_DATA}
#' (a folder, for example a checkout of
#' \url{https://github.com/slotaudit/slotaudit-data}, or an https address),
#' then the repository on GitHub. Downloads are kept for the R session only;
#' set the option \code{slotauditr.cache} to a folder of your own to keep them
#' longer. If a file on the web is missing or has changed, the functions that
#' read it say so in a message and return \code{NULL}.
#'
#' Two data sets need no connection: \code{\link{big_bass_bonanza}} (one study,
#' 50,000 counted spins) and \code{\link{slot_studies}} (all studies of release
#' 1.6.0, one row per way of playing).
#'
#' @keywords internal
"_PACKAGE"
