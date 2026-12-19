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
#' \url{https://github.com/Matzedoon/slotaudit-data}, or an https address),
#' then the repository on GitHub. Downloads are cached in
#' \code{tools::R_user_dir("slotauditr", "cache")}; set the option
#' \code{slotauditr.cache} to use another folder.
#'
#' @keywords internal
"_PACKAGE"
