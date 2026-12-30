new_sa_rounds <- function(df, study) {
  rownames(df) <- NULL
  attr(df, "study") <- study
  class(df) <- c("sa_rounds", "data.frame")
  df
}

#' Read the rounds of a study
#'
#' Reads \code{rounds.csv} of a study: one row per paid round, in the order
#' played. The file is read from a local checkout of the data repository when
#' the option \code{slotauditr.data} or the environment variable
#' \code{SLOTAUDIT_DATA} names one, otherwise downloaded from GitHub, once per
#' R session (see \link{slotauditr-package} to keep downloads longer).
#'
#' @param study The study folder name, as in the \code{study} column of
#'   \code{\link{sa_studies}()}. A slot that was counted twice has its second
#'   count under \code{"<study>/repeat"}.
#' @param mode Optional: only the rounds of this mode (\code{"standard"},
#'   \code{"ante"}, \code{"bonus_buy"}, \code{"super_bonus_buy"}, and on The
#'   Dog House Megaways its two bonus buys at one price,
#'   \code{"bonus_buy_raining_wilds"} and \code{"bonus_buy_sticky_wilds"}).
#' @param refresh Download again, even if this session already did.
#'
#' @return A data frame of class \code{sa_rounds} with the columns
#'   \code{mode}, \code{session}, \code{round}, \code{debit_credits} (what the
#'   round cost), \code{return_credits} (what it paid back, free spins
#'   included) and \code{free_spin_steps}. Demo credits, not money. The study
#'   is kept in the attribute \code{"study"}. If the file cannot be downloaded
#'   or read, a message says why and the result is \code{NULL}.
#'
#' @details Source: \code{https://slotaudit.com/studies/<study>}. Data CC BY
#'   4.0. One study comes with the package: \code{\link{big_bass_bonanza}}.
#' @examples
#' \donttest{
#' r <- sa_rounds("wild-west-gold-50000-spins-1000-bonus-buys", mode = "bonus_buy")
#' if (!is.null(r)) sa_return(r)
#' }
#' @export
sa_rounds <- function(study, mode = NULL, refresh = FALSE) {
  sa_check_study(study)
  if (!is.null(mode) && (!is.character(mode) || length(mode) != 1L || is.na(mode))) {
    stop("`mode` must be one mode name. ", sa_source_line(study), call. = FALSE)
  }
  df <- sa_read(paste0("studies/", study, "/rounds.csv"), refresh = refresh, study = study, read = function(path) {
    df <- utils::read.csv(
      path, stringsAsFactors = FALSE,
      colClasses = c("character", "integer", "integer", "numeric", "numeric", "integer"))
    want <- c("mode", "session", "round", "debit_credits", "return_credits", "free_spin_steps")
    if (!identical(names(df), want)) {
      stop("rounds.csv of ", study, " does not have the expected columns (",
           paste(want, collapse = ", "), "). ", sa_source_line(study), call. = FALSE)
    }
    df
  })
  if (is.null(df)) return(invisible(NULL))
  if (!is.null(mode)) {
    keep <- df$mode == mode
    if (!any(keep)) {
      stop(study, " has no rounds in mode '", mode, "'; modes: ",
           paste(unique(df$mode), collapse = ", "), ". ", sa_source_line(study), call. = FALSE)
    }
    df <- df[keep, , drop = FALSE]
  }
  new_sa_rounds(df, study)
}

#' @export
print.sa_rounds <- function(x, ...) {
  study <- attr(x, "study")
  plain <- as.data.frame(unclass(x), stringsAsFactors = FALSE)
  attr(plain, "study") <- NULL
  cat("SlotAudit rounds: ", nrow(plain), " paid rounds, modes: ",
      paste(unique(plain$mode), collapse = ", "), "\n", sep = "")
  if (nrow(plain)) {
    cat("Study: ", sa_page(study), "\n", sep = "")
  }
  print(utils::head(plain, 6L), row.names = FALSE, ...)
  if (nrow(plain) > 6L) cat("... ", nrow(plain) - 6L, " more rows\n", sep = "")
  cat(sa_source_line(study), "\n", sep = "")
  invisible(x)
}

#' The RTP the demo states
#'
#' Reads \code{manifest.json} of the study and returns the RTP in percent that
#' the studio's demo states for each mode (\code{measurement.rtp.percentByMode}).
#' The few fields needed are read with base R, so no JSON package is required.
#' Where the demo states no RTP per mode (The Dog House, for example),
#' the vector is empty and a message says that the studio's own
#' figure, where it gives one, is in \code{\link{sa_studies}()}, with
#' \code{stated_rtp_source} \code{"studio"}.
#'
#' @inheritParams sa_rounds
#' @return A named numeric vector, one value per mode, in percent; empty where
#'   the demo states none. If the file cannot be downloaded or read, a message
#'   says why and the result is \code{NULL}.
#' @details Source: \code{https://slotaudit.com/studies/<study>}.
#' @examples
#' \donttest{
#' sa_stated_rtp("big-bass-bonanza-50000-standard-spins")
#' }
#' @export
sa_stated_rtp <- function(study, refresh = FALSE) {
  sa_check_study(study)
  out <- sa_read(paste0("studies/", study, "/manifest.json"), refresh = refresh, study = study, read = function(path) {
    text <- paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    block <- regmatches(text, regexpr("\"percentByMode\"\\s*:\\s*\\{[^}]*\\}", text))
    if (length(block) != 1L) {
      if (grepl("\"basis\"\\s*:\\s*\"unavailable\"", text)) {
        message("The demo of ", study, " states no RTP per mode; where the studio gives one, it is in ",
                "sa_studies(), with stated_rtp_source \"studio\". ", sa_source_line(study))
        return(structure(numeric(0), names = character(0)))
      }
      stop("manifest.json of ", study, " has no measurement.rtp.percentByMode. ",
           sa_source_line(study), call. = FALSE)
    }
    pairs <- regmatches(block, gregexpr("\"[A-Za-z_]+\"\\s*:\\s*\"?[0-9.]+\"?", block))[[1]]
    if (!length(pairs)) {
      stop("Could not read the RTP figures in manifest.json of ", study, ". ",
           sa_source_line(study), call. = FALSE)
    }
    keys <- gsub("\"", "", sub(":.*$", "", pairs))
    vals <- as.numeric(gsub("[\" ]", "", sub("^[^:]*:", "", pairs)))
    names(vals) <- trimws(keys)
    vals
  })
  if (is.null(out)) return(invisible(NULL))
  out
}
