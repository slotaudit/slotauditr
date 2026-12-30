#' List the studies
#'
#' Reads the list of studies, one row per study and mode, with the RTP the
#' demo states, what the sample paid back and the middle 100-spin stretch.
#'
#' @param source Where the list comes from: a path or address of
#'   \code{summary.csv} of the data repository. The default is the
#'   \code{summary.csv} next to the data (see the package help for where
#'   that is). \code{"https://slotaudit.com/data/v1/studies.json"} reads the
#'   list slotaudit.com itself serves; a \code{.json} source needs the
#'   \pkg{jsonlite} package.
#' @param refresh Download again, even if this session already did.
#'
#' @return A data frame of class \code{sa_studies} with the columns of
#'   \code{summary.csv}: \code{study}, \code{game}, \code{studio},
#'   \code{published}, \code{mode}, \code{paid_rounds}, \code{sessions},
#'   \code{cost_per_round_credits}, \code{stated_rtp_percent},
#'   \code{stated_rtp_source} (\code{game}: the demo states it; \code{studio}:
#'   the studio's own game page, where the demo states none for the mode; both \code{NA}
#'   where no figure is stated for the mode, as for the two bonus buys of The
#'   Dog House Megaways),
#'   \code{observed_return_percent}, \code{observed_return_ci95_low},
#'   \code{observed_return_ci95_high}, \code{middle_100_spin_return_percent},
#'   \code{study_page}. A slot that was counted twice has its second count in
#'   rows of its own, with \code{study} ending in \code{/repeat}; the two are
#'   never added up or averaged. The list slotaudit.com serves has no sessions and no
#'   cost per round (both \code{NA}), gives the stated RTP only where the demo
#'   states it, and has the middle stretch in whole percent, as the study page
#'   prints it. If the list cannot be downloaded or read, a message says why
#'   and the result is \code{NULL}.
#'
#' @details Source: \url{https://slotaudit.com/studies}. Data CC BY 4.0. The
#'   list of release 1.7.0 comes with the package: \code{\link{slot_studies}}.
#' @examples
#' \donttest{
#' studies <- sa_studies()
#' }
#' @export
sa_studies <- function(source = NULL, refresh = FALSE) {
  if (is.null(source)) source <- paste0(sa_data_source(), "/summary.csv")
  file <- basename(source)
  if (sa_is_url(source) && !grepl("^[A-Za-z0-9._-]+$", file)) {
    stop("`source` must end in a file name. ", sa_source_line(), call. = FALSE)
  }
  json <- grepl("\\.json$", file, ignore.case = TRUE)
  if (json && !requireNamespace("jsonlite", quietly = TRUE)) {
    stop("Reading a .json list needs the 'jsonlite' package; use summary.csv ",
         "or install jsonlite. ", sa_source_line(), call. = FALSE)
  }
  out <- sa_read(file, source = dirname(source), refresh = refresh, read = function(path) {
    out <- if (json) {
      sa_site_studies(jsonlite::fromJSON(path, simplifyVector = FALSE)$studies)
    } else {
      utils::read.csv(path, stringsAsFactors = FALSE, encoding = "UTF-8", na.strings = c("", "NA"))
    }
    if (!"study" %in% names(out)) {
      stop("The study list has no `study` column. ", sa_source_line(), call. = FALSE)
    }
    out
  })
  if (is.null(out)) return(invisible(NULL))
  class(out) <- c("sa_studies", "data.frame")
  out
}

# The list slotaudit.com serves (/data/v1/studies.json) as rows of summary.csv, one per study and mode.
sa_site_studies <- function(studies) {
  num <- function(x) if (is.null(x)) NA_real_ else as.numeric(x)
  # A second count stands inside its study there, and in rows of its own in summary.csv.
  studies <- unlist(lapply(studies, function(s) c(list(s), lapply(s$repeats, function(again) {
    s$id <- paste0(s$id, "/repeat")
    s$modes <- again$modes
    s
  }))), recursive = FALSE)
  rows <- lapply(studies, function(s) lapply(names(s$modes), function(mode) {
    m <- s$modes[[mode]]
    ci <- unlist(m$return_percent_interval_95)
    stated <- num(m$stated_rtp_percent)
    data.frame(
      study = s$id, game = s$slot, studio = s$studio, published = s$published, mode = mode,
      paid_rounds = as.integer(m$counted_rounds), sessions = NA_integer_,
      cost_per_round_credits = NA_real_, stated_rtp_percent = stated,
      stated_rtp_source = if (is.na(stated)) NA_character_ else "game",
      observed_return_percent = num(m$observed_return_percent),
      observed_return_ci95_low = num(ci[1]), observed_return_ci95_high = num(ci[2]),
      middle_100_spin_return_percent = num(m$middle_100_spin_return_percent),
      study_page = s$page, stringsAsFactors = FALSE)
  }))
  do.call(rbind, unlist(rows, recursive = FALSE))
}

#' @export
print.sa_studies <- function(x, ...) {
  studies <- unique(as.data.frame(unclass(x), stringsAsFactors = FALSE)$study)
  cat("SlotAudit studies: ", length(studies), " studies, ", nrow(x),
      " study-mode rows\n", sep = "")
  plain <- as.data.frame(unclass(x), stringsAsFactors = FALSE)
  cols <- intersect(c("study", "mode", "paid_rounds", "stated_rtp_percent", "stated_rtp_source",
                      "observed_return_percent", "middle_100_spin_return_percent"),
                    names(plain))
  print(plain[, cols, drop = FALSE], row.names = FALSE, ...)
  cat("Study pages: ", sa_site, "/studies/<study>\n", sep = "")
  cat(sa_source_line(), "\n", sep = "")
  invisible(x)
}
