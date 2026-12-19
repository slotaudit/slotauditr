# These tests mirror the Python tests of the data repository
# (python/tests/test_slotaudit.py). They read the full files: from the folder in
# SLOTAUDIT_DATA when it is set (a checkout of slotaudit/slotaudit-data), else
# from GitHub (skipped offline).

# What the live study pages print for "the middle 100-spin stretch",
# read on slotaudit.com on 2026-12-19 (same table as the Python tests).
PAGE_MIDDLE_100 <- data.frame(
  study = c("big-bass-bonanza-50000-standard-spins",
            "gates-of-olympus-1000-standard-v-ante",
            "gates-of-olympus-1000-standard-v-ante",
            "gates-of-olympus-standard-v-ante-v-bonus-buy",
            "gates-of-olympus-standard-v-ante-v-bonus-buy",
            "gates-of-olympus-super-scatter-standard-v-ante-v-two-bonus-buys",
            "gates-of-olympus-super-scatter-standard-v-ante-v-two-bonus-buys",
            "starlight-princess-1000-standard-v-ante-v-bonus-buy",
            "starlight-princess-1000-standard-v-ante-v-bonus-buy",
            "sugar-rush-1000-spins-v-two-bonus-buys",
            "sugar-rush-50000-spins-1000-bonus-buys",
            "sweet-bonanza-1000-standard-v-ante-v-two-bonus-buys",
            "sweet-bonanza-1000-standard-v-ante-v-two-bonus-buys"),
  mode = c("standard", "standard", "ante", "standard", "ante", "standard", "ante",
           "standard", "ante", "standard", "standard", "standard", "ante"),
  page = c(74, 62, 61, 62, 58, 55, 51, 63, 58, 65, 66, 79, 69),
  stringsAsFactors = FALSE
)

local_real_data <- function(env = parent.frame()) {
  local <- Sys.getenv("SLOTAUDIT_DATA", "")
  if (nzchar(local) && !sa_is_url_test(local)) {
    old <- options(slotauditr.data = local, slotauditr.cache = tempfile("sa-cache"))
  } else {
    testthat::skip_if_offline("raw.githubusercontent.com")
    old <- options(slotauditr.data = NULL, slotauditr.cache = tempfile("sa-cache"))
  }
  withr::defer(options(old), envir = env)
  invisible(nzchar(local))
}
sa_is_url_test <- function(x) grepl("^https?://", x)

test_that("the middle stretch rounds to what the study pages print", {
  local <- local_real_data()
  rows <- if (local) seq_len(nrow(PAGE_MIDDLE_100)) else 1:3  # offline-friendly subset when downloading
  for (i in rows) {
    r <- sa_rounds(PAGE_MIDDLE_100$study[i], mode = PAGE_MIDDLE_100$mode[i])
    middle <- as.numeric(sa_middle_stretch(r, 100))
    expect_equal(floor(middle + 0.5), PAGE_MIDDLE_100$page[i],
                 info = paste(PAGE_MIDDLE_100$study[i], PAGE_MIDDLE_100$mode[i]))
  }
})

test_that("the return equals observedReturnPercent of analysis.json", {
  skip_if_not_installed("jsonlite")
  local <- local_real_data()
  studies <- if (local) unique(PAGE_MIDDLE_100$study) else PAGE_MIDDLE_100$study[1]
  for (study in studies) {
    path <- slotauditr:::sa_fetch(paste0("studies/", study, "/analysis.json"), study = study)
    analysis <- jsonlite::fromJSON(path, simplifyVector = FALSE)
    for (mode in names(analysis$modes)) {
      fig <- analysis$modes[[mode]]
      r <- sa_rounds(study, mode = mode)
      expect_equal(nrow(r), fig$acceptedRounds, info = paste(study, mode))
      expect_equal(as.numeric(sa_return(r)), fig$observedReturnPercent, tolerance = 1e-9,
                   info = paste(study, mode))
      expect_lt(abs(as.numeric(sa_return(r)) - fig$observedReturnPercent), 1e-6)
    }
  }
})

test_that("the stated RTP is the manifest figure", {
  local_real_data()
  expect_equal(sa_stated_rtp("big-bass-bonanza-50000-standard-spins"), c(standard = 96.71))
})

test_that("summary.csv lists every study and the page figures", {
  local <- local_real_data()
  s <- sa_studies()
  expect_true("big-bass-bonanza-50000-standard-spins" %in% s$study)
  if (local) expect_equal(length(unique(s$study)), 8)
  i <- which(s$study == "big-bass-bonanza-50000-standard-spins" & s$mode == "standard")
  expect_equal(floor(s$middle_100_spin_return_percent[i] + 0.5), 74)
})

test_that("a simulated 100-spin session median sits below its mean", {
  local_real_data()
  r <- sa_rounds("big-bass-bonanza-50000-standard-spins", mode = "standard")
  sims <- sa_simulate_sessions(r, spins = 100, n = 2000, seed = 7)
  v <- as.numeric(sims)
  expect_lt(abs(mean(v) - as.numeric(sa_return(r))), 5)
  expect_lt(slotauditr:::sa_quantile(v, 0.5), mean(v))
})
