sa_site <- "https://slotaudit.com"
sa_remote <- "https://raw.githubusercontent.com/slotaudit/slotaudit-data/main"

sa_page <- function(study = NULL) {
  if (is.null(study) || length(study) != 1L || is.na(study)) {
    return(paste0(sa_site, "/studies"))
  }
  # A second count of a slot, "<study>/repeat", stands on the page of its study.
  paste0(sa_site, "/studies/", sub("/repeat$", "", study))
}

sa_source_line <- function(study = NULL) {
  paste0("Source: ", sa_page(study), " (data CC BY 4.0, demo credits, not money)")
}

sa_check_study <- function(study) {
  if (!is.character(study) || length(study) != 1L || is.na(study) ||
      !grepl("^[A-Za-z0-9._-]+(/repeat)?$", study)) {
    stop("`study` must be one study folder name such as ",
         "\"big-bass-bonanza-50000-standard-spins\"; see sa_studies(). ",
         sa_source_line(), call. = FALSE)
  }
  invisible(study)
}

sa_data_source <- function() {
  src <- getOption("slotauditr.data")
  if (is.null(src) || !nzchar(src)) src <- Sys.getenv("SLOTAUDIT_DATA", "")
  if (!nzchar(src)) src <- sa_remote
  sub("[/\\\\]+$", "", src)
}

sa_is_url <- function(x) grepl("^https?://", x)

# Downloads are kept for the R session; the option slotauditr.cache names a folder that keeps them longer.
sa_cache_dir <- function() {
  dir <- getOption("slotauditr.cache")
  if (is.null(dir) || !nzchar(dir)) dir <- file.path(tempdir(), "slotauditr")
  dir
}

# Returns the path of a file of the data repository (relative path `rel`),
# reading it from a local folder or downloading it once into the cache.
sa_fetch <- function(rel, source = sa_data_source(), refresh = FALSE, study = NULL) {
  if (!sa_is_url(source)) {
    path <- file.path(source, rel)
    if (!file.exists(path)) {
      stop("File not found: ", path, ". ", sa_source_line(study), call. = FALSE)
    }
    return(path)
  }
  path <- file.path(sa_cache_dir(), rel)
  if (file.exists(path) && !isTRUE(refresh)) return(path)
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  url <- paste0(source, "/", rel)
  tmp <- tempfile(fileext = ".part")
  on.exit(unlink(tmp), add = TRUE)
  ok <- tryCatch({
    utils::download.file(url, tmp, mode = "wb", quiet = TRUE)
    TRUE
  }, error = function(e) conditionMessage(e), warning = function(w) conditionMessage(w))
  if (!isTRUE(ok) || !file.exists(tmp) || file.size(tmp) == 0) {
    stop("Could not download ", url, if (is.character(ok)) paste0(" (", ok, ")"),
         ". ", sa_source_line(study), call. = FALSE)
  }
  file.copy(tmp, path, overwrite = TRUE)
  message("slotauditr: downloaded ", rel, ". ", sa_source_line(study))
  path
}

# Reads the file `rel` with the function `read`. In a local folder a missing or broken file is an
# error. On the web it gives a message and NULL, as CRAN asks of packages that use Internet resources.
sa_read <- function(rel, read, source = sa_data_source(), refresh = FALSE, study = NULL) {
  if (!sa_is_url(source)) return(read(sa_fetch(rel, source, study = study)))
  tryCatch(suppressWarnings(read(sa_fetch(rel, source, refresh, study))), error = function(e) {
    unlink(file.path(sa_cache_dir(), rel))
    message("slotauditr: nothing was read. ", conditionMessage(e))
    NULL
  })
}

# Quantile with linear interpolation between the two nearest values: the rule
# of the study pages (identical to stats::quantile(type = 7)).
sa_quantile <- function(sorted, p) {
  n <- length(sorted)
  if (n == 0L) stop("no values", call. = FALSE)
  at <- (n - 1) * p
  low <- floor(at)
  high <- if (at > low) min(low + 1, n - 1) else low
  sorted[low + 1] + (sorted[high + 1] - sorted[low + 1]) * (at - low)
}

sa_page_round <- function(x) floor(x + 0.5)
