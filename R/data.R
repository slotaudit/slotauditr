#' 50,000 counted spins of Big Bass Bonanza
#'
#' Every round of the study
#' \url{https://slotaudit.com/studies/big-bass-bonanza-50000-standard-spins}:
#' 50,000 standard spins of the slot Big Bass Bonanza (Pragmatic Play), played
#' in the studio's official demo in December 2026 at 0.10 demo credits a spin,
#' in 53 sessions. The demo states a return to player (RTP) of 96.71 percent.
#'
#' @format A data frame of class \code{sa_rounds} with 50,000 rows, one per
#'   paid round, in the order played within each session, and 6 columns:
#' \describe{
#'   \item{mode}{The way of playing; \code{"standard"} in every row.}
#'   \item{session}{Number of the playing session, 1 to 53.}
#'   \item{round}{Place of the round in its session, starting at 1.}
#'   \item{debit_credits}{What the round cost, in demo credits.}
#'   \item{return_credits}{What the round paid back in all, free spins
#'     included, in demo credits.}
#'   \item{free_spin_steps}{Free spins the round contained; 0 means none.}
#' }
#'
#' @details Demo credits, not money. The rounds are one sample: they do not
#'   prove the game's true return and say nothing about any casino. Data
#'   CC BY 4.0: credit SlotAudit and link the study page above. The same
#'   rounds are returned by
#'   \code{sa_rounds("big-bass-bonanza-50000-standard-spins")}.
#'
#' @source Karajanov M (2026). SlotAudit data, version 1.7.0. Zenodo.
#'   \doi{10.5281/zenodo.25420147}
#' @examples
#' sa_return(big_bass_bonanza)
#'
#' # The middle spin pays nothing; the average one pays back 91 percent of its cost.
#' times <- big_bass_bonanza$return_credits / big_bass_bonanza$debit_credits
#' summary(times)
"big_bass_bonanza"

#' The 23 studies of release 1.7.0
#'
#' What the studio states and what the counted rounds paid back, for each of
#' the 62 ways of playing in the 23 studies that SlotAudit had published on 24
#' December 2026: 1,878,000 counted rounds of slots by Pragmatic Play.
#' \code{\link{sa_studies}()} reads the list as it is today.
#'
#' @format A data frame of class \code{sa_studies} with 62 rows, one per study
#'   and way of playing, and the 15 columns described at
#'   \code{\link{sa_studies}()}. Dashes in the names of the games are written
#'   as hyphens.
#'
#' @details The 95 percent ranges (\code{observed_return_ci95_low} and
#'   \code{observed_return_ci95_high}) come from drawing whole sessions again
#'   at random. The studio states an RTP for 57 of the 62 ways. Demo credits,
#'   not money. Data CC BY 4.0: credit SlotAudit and link the study page in
#'   the column \code{study_page}.
#'
#' @source Karajanov M (2026). SlotAudit data, version 1.7.0. Zenodo.
#'   \doi{10.5281/zenodo.25420147}
#' @examples
#' # How often does the 95 percent range of a count hold the stated RTP?
#' with(slot_studies, table(stated_rtp_percent >= observed_return_ci95_low &
#'                          stated_rtp_percent <= observed_return_ci95_high))
"slot_studies"
