sa_study_of <- function(x) {
  s <- attr(x, "study")
  if (is.null(s)) NULL else s
}

sa_check_rounds <- function(rounds) {
  need <- c("mode", "debit_credits", "return_credits")
  if (!is.data.frame(rounds) || !all(need %in% names(rounds))) {
    stop("`rounds` must be the result of sa_rounds() (columns ",
         paste(need, collapse = ", "), "). ", sa_source_line(), call. = FALSE)
  }
  invisible(rounds)
}

sa_one_mode <- function(rounds) {
  modes <- unique(rounds$mode)
  if (length(modes) != 1L) {
    stop("pass one mode at a time, got ", paste(sort(modes), collapse = ", "),
         "; use sa_rounds(study, mode = ...). ", sa_source_line(sa_study_of(rounds)),
         call. = FALSE)
  }
  modes
}

new_sa_figure <- function(value, what, rounds, extra = NULL) {
  structure(value, what = what, study = sa_study_of(rounds), extra = extra,
            class = c("sa_figure", "numeric"))
}

#' @export
print.sa_figure <- function(x, ...) {
  cat(attr(x, "what"), ": ", format(round(as.numeric(unclass(x)), 2), nsmall = 2), "%\n", sep = "")
  extra <- attr(x, "extra")
  if (!is.null(extra)) cat(extra, "\n", sep = "")
  cat(sa_source_line(attr(x, "study")), "\n", sep = "")
  invisible(x)
}

#' What rounds paid back, in percent of what they cost
#'
#' \code{100 * sum(return_credits) / sum(debit_credits)}. Pass the rounds of
#' one mode to compare with the RTP the demo states for that mode.
#'
#' @param rounds Rounds from \code{\link{sa_rounds}()}.
#' @return A number of class \code{sa_figure} (use \code{as.numeric()} for the
#'   bare value); printing it names the study page.
#' @details Source: \code{https://slotaudit.com/studies/<study>}. A count is
#'   one sample, not proof of a game's true return.
#' @examples
#' d <- data.frame(mode = "standard", debit_credits = c(1, 1, 1, 1),
#'                 return_credits = c(0, 0, 0, 2))
#' as.numeric(sa_return(d))
#' @export
sa_return <- function(rounds) {
  sa_check_rounds(rounds)
  cost <- sum(rounds$debit_credits)
  if (!(cost > 0)) stop("no stake in these rounds. ", sa_source_line(sa_study_of(rounds)), call. = FALSE)
  new_sa_figure(100 * sum(rounds$return_credits) / cost, "Return of the counted rounds", rounds,
                paste0(nrow(rounds), " paid rounds"))
}

#' Return of each run of consecutive rounds
#'
#' Cuts the rounds of one mode, in the order played with sessions end to end,
#' into consecutive runs of \code{size} paid rounds (a last, shorter run is
#' dropped) and returns each run's return in percent of its cost, sorted.
#'
#' @param rounds Rounds of one mode from \code{\link{sa_rounds}()}.
#' @param size Rounds per run; 100 is the stretch of the study pages.
#' @return A sorted numeric vector of class \code{sa_stretches}.
#' @details Source: \code{https://slotaudit.com/studies/<study>}.
#' @examples
#' d <- data.frame(mode = "standard", debit_credits = rep(1, 6),
#'                 return_credits = c(0, 0, 3, 0, 1, 0))
#' unclass(sa_stretches(d, size = 3))
#' @export
sa_stretches <- function(rounds, size = 100) {
  sa_check_rounds(rounds)
  if (!is.numeric(size) || length(size) != 1L || is.na(size) || size < 1 || size != round(size)) {
    stop("`size` must be a whole number of at least 1. ",
         sa_source_line(sa_study_of(rounds)), call. = FALSE)
  }
  mode <- sa_one_mode(rounds)
  runs <- nrow(rounds) %/% size
  if (runs < 1L) {
    stop("fewer than ", size, " rounds; no stretch to cut. ",
         sa_source_line(sa_study_of(rounds)), call. = FALSE)
  }
  used <- seq_len(runs * size)
  paid <- colSums(matrix(rounds$return_credits[used], nrow = size))
  cost <- colSums(matrix(rounds$debit_credits[used], nrow = size))
  structure(sort(100 * paid / cost), study = sa_study_of(rounds), size = size, mode = mode,
            class = c("sa_stretches", "numeric"))
}

#' @export
print.sa_stretches <- function(x, ...) {
  v <- as.numeric(unclass(x))
  q <- vapply(c(0, 0.05, 0.5, 0.95, 1), function(p) sa_quantile(v, p), numeric(1))
  cat("Returns of ", length(v), " consecutive runs of ", attr(x, "size"),
      " paid rounds (mode ", attr(x, "mode"), "), percent of cost\n", sep = "")
  cat("min ", format(round(q[1], 1), nsmall = 1), " | 5% ", format(round(q[2], 1), nsmall = 1),
      " | median ", format(round(q[3], 1), nsmall = 1), " | 95% ", format(round(q[4], 1), nsmall = 1),
      " | max ", format(round(q[5], 1), nsmall = 1), "\n", sep = "")
  cat(sa_source_line(attr(x, "study")), "\n", sep = "")
  invisible(x)
}

#' The middle stretch: what usually happens over 100 spins
#'
#' The median (linear interpolation) of the returns of consecutive runs of
#' \code{size} paid rounds of one mode, in the order played, sessions end to
#' end. This is the "middle 100-spin stretch" the study pages print, rounded
#' to whole percent. It sits below the stated RTP for games where a few big
#' wins carry much of the return.
#'
#' @inheritParams sa_stretches
#' @return A number of class \code{sa_figure}; printing it names the study
#'   page.
#' @details Source: \code{https://slotaudit.com/studies/<study>}.
#' @examples
#' d <- data.frame(mode = "standard", debit_credits = rep(1, 6),
#'                 return_credits = c(0, 0, 3, 0, 1, 0))
#' as.numeric(sa_middle_stretch(d, size = 3))
#' @export
sa_middle_stretch <- function(rounds, size = 100) {
  s <- sa_stretches(rounds, size)
  new_sa_figure(sa_quantile(as.numeric(unclass(s)), 0.5),
                paste0("Middle ", size, "-spin stretch (median)"), rounds,
                paste0("of ", length(s), " consecutive runs of ", size, " paid rounds, mode ",
                       attr(s, "mode"), "; the study page prints ",
                       sa_page_round(sa_quantile(as.numeric(unclass(s)), 0.5)), "%"))
}

#' Simulate sessions by resampling the counted rounds
#'
#' Draws \code{n} sessions of \code{spins} rounds each, at random with
#' replacement from the counted rounds, and returns each session's return in
#' percent of its stake. It can never produce a round the count did not see:
#' rare top wins are under-represented in any sample. The random numbers are
#' R's, so results do not match the Python package's for the same seed.
#'
#' @param rounds Rounds of one mode from \code{\link{sa_rounds}()}.
#' @param spins Rounds per simulated session.
#' @param n Number of sessions.
#' @param seed Optional seed; the global random state is restored afterwards.
#' @return A sorted numeric vector of class \code{sa_simulation}.
#' @details Source: \code{https://slotaudit.com/studies/<study>}.
#' @examples
#' d <- data.frame(mode = "standard", debit_credits = rep(1, 6),
#'                 return_credits = c(0, 0, 3, 0, 1, 0))
#' unclass(sa_simulate_sessions(d, spins = 4, n = 5, seed = 1))
#' @export
sa_simulate_sessions <- function(rounds, spins = 100, n = 10000, seed = NULL) {
  sa_check_rounds(rounds)
  study <- sa_study_of(rounds)
  if (!is.numeric(spins) || length(spins) != 1L || is.na(spins) || spins < 1 || spins != round(spins) ||
      !is.numeric(n) || length(n) != 1L || is.na(n) || n < 1 || n != round(n)) {
    stop("`spins` and `n` must be whole numbers of at least 1. ", sa_source_line(study), call. = FALSE)
  }
  mode <- sa_one_mode(rounds)
  if (!is.null(seed)) {
    had <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
    if (had) old <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
    on.exit({
      if (had) assign(".Random.seed", old, envir = globalenv())
      else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
    }, add = TRUE)
    set.seed(seed)
  }
  total <- nrow(rounds)
  paid <- rounds$return_credits
  cost <- rounds$debit_credits
  out <- numeric(n)
  per_chunk <- max(1, floor(5e6 / spins))
  done <- 0
  while (done < n) {
    k <- min(per_chunk, n - done)
    idx <- sample.int(total, spins * k, replace = TRUE)
    out[done + seq_len(k)] <- 100 * colSums(matrix(paid[idx], nrow = spins)) /
      colSums(matrix(cost[idx], nrow = spins))
    done <- done + k
  }
  structure(sort(out), study = study, spins = spins, mode = mode,
            class = c("sa_simulation", "numeric"))
}

#' @export
print.sa_simulation <- function(x, ...) {
  v <- as.numeric(unclass(x))
  q <- vapply(c(0.05, 0.5, 0.95), function(p) sa_quantile(v, p), numeric(1))
  cat(length(v), " simulated sessions of ", attr(x, "spins"), " rounds (mode ", attr(x, "mode"),
      "), percent of stake\n", sep = "")
  cat("5% ", format(round(q[1], 1), nsmall = 1), " | median ", format(round(q[2], 1), nsmall = 1),
      " | 95% ", format(round(q[3], 1), nsmall = 1), " | mean ",
      format(round(mean(v), 1), nsmall = 1), "\n", sep = "")
  cat(sa_source_line(attr(x, "study")), "\n", sep = "")
  invisible(x)
}
