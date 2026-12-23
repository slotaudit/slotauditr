#' List the studies
#'
#' Reads the list of studies, one row per study and mode, with the RTP the
#' demo states, what the sample paid back and the middle 100-spin stretch.
#'
#' @param source Where the list comes from: a path or address of
#'   \code{summary.csv} of the data repository. The default is the
#'   \code{summary.csv} next to the data (see the package help for where
#'   that is). Once SlotAudit serves it,
#'   \code{"https://slotaudit.com/data/v1/studies.json"} can be given; a
#'   \code{.json} source needs the \pkg{jsonlite} package.
#' @param refresh Download again even if a cached copy exists.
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
#'   \code{study_page}.
#'
#' @details Source: \url{https://slotaudit.com/studies}. Data CC BY 4.0.
#' @examples
#' \dontrun{
#' sa_studies()
#' }
#' @export
sa_studies <- function(source = NULL, refresh = FALSE) {
  if (is.null(source)) source <- paste0(sa_data_source(), "/summary.csv")
  path <- source
  if (sa_is_url(source)) {
    base <- sub("/[^/]*$", "", source)
    file <- sub("^.*/", "", source)
    if (!grepl("^[A-Za-z0-9._-]+$", file)) {
      stop("`source` must end in a file name. ", sa_source_line(), call. = FALSE)
    }
    path <- sa_fetch(file, source = base, refresh = refresh)
  } else if (!file.exists(path)) {
    stop("File not found: ", path, ". ", sa_source_line(), call. = FALSE)
  }
  if (grepl("\\.json$", path, ignore.case = TRUE)) {
    if (!requireNamespace("jsonlite", quietly = TRUE)) {
      stop("Reading a .json list needs the 'jsonlite' package; use summary.csv ",
           "or install jsonlite. ", sa_source_line(), call. = FALSE)
    }
    out <- as.data.frame(jsonlite::fromJSON(path), stringsAsFactors = FALSE)
  } else {
    out <- utils::read.csv(path, stringsAsFactors = FALSE, encoding = "UTF-8", na.strings = c("", "NA"))
  }
  if (!"study" %in% names(out)) {
    stop("The study list has no `study` column. ", sa_source_line(), call. = FALSE)
  }
  class(out) <- c("sa_studies", "data.frame")
  out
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
