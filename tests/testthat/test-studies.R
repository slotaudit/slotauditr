# These tests mirror the Python tests of the data repository
# (python/tests/test_slotaudit.py). They read the full files: from the folder in
# SLOTAUDIT_DATA when it is set (a checkout of slotaudit/slotaudit-data), else
# from GitHub (skipped offline).

# What the live study pages print for "the middle 100-spin stretch",
# read on slotaudit.com on 2026-12-19, for the two Dog House studies on 2026-12-20
# for The Dog House Megaways, Starlight Princess and Big Bass Splash 1000 on
# 2026-12-21, and for the nine studies of 2026-12-23 on that day (same table as
# the Python tests).
PAGE_MIDDLE_100 <- data.frame(
  study = c("big-bass-bonanza-50000-standard-spins",
            "big-bass-splash-1000-standard-v-ante-v-two-bonus-buys",
            "big-bass-splash-1000-standard-v-ante-v-two-bonus-buys",
            "big-bass-splash-50000-spins-1000-bonus-buys",
            "big-bass-trophy-catch-standard-v-ante-v-two-bonus-buys",
            "big-bass-trophy-catch-standard-v-ante-v-two-bonus-buys",
            "bigger-bass-bonanza-100000-standard-spins",
            "bigger-bass-splash-standard-v-ante-v-two-bonus-buys",
            "bigger-bass-splash-standard-v-ante-v-two-bonus-buys",
            "gates-of-olympus-1000-standard-v-ante",
            "gates-of-olympus-1000-standard-v-ante",
            "gates-of-olympus-standard-v-ante-v-bonus-buy",
            "gates-of-olympus-standard-v-ante-v-bonus-buy",
            "gates-of-olympus-super-scatter-standard-v-ante-v-two-bonus-buys",
            "gates-of-olympus-super-scatter-standard-v-ante-v-two-bonus-buys",
            "starlight-princess-1000-standard-v-ante-v-bonus-buy",
            "starlight-princess-1000-standard-v-ante-v-bonus-buy",
            "starlight-princess-standard-v-ante-v-bonus-buy",
            "starlight-princess-standard-v-ante-v-bonus-buy",
            "sugar-rush-1000-spins-v-two-bonus-buys",
            "sugar-rush-50000-spins-1000-bonus-buys",
            "sweet-bonanza-1000-standard-v-ante-v-two-bonus-buys",
            "sweet-bonanza-1000-standard-v-ante-v-two-bonus-buys",
            "sweet-rush-bonanza-standard-v-ante-v-two-bonus-buys",
            "sweet-rush-bonanza-standard-v-ante-v-two-bonus-buys",
            "the-dog-house-100000-standard-spins",
            "the-dog-house-dog-or-alive-50000-spins-1000-bonus-buys",
            "the-dog-house-megaways-50000-spins-2000-bonus-buys",
            "wild-west-gold-50000-spins-1000-bonus-buys",
            "wolf-gold-100000-standard-spins",
            "wolf-gold-4-pack-50000-spins-1000-bonus-buys",
            "zeus-vs-hades-50000-hades-spins-v-two-bonus-buys"),
  mode = c("standard", "standard", "ante", "standard", "standard", "ante", "standard",
           "standard", "ante", "standard", "ante", "standard", "ante", "standard",
           "ante", "standard", "ante", "standard", "ante", "standard", "standard",
           "standard", "ante", "standard", "ante", "standard", "standard", "standard",
           "standard", "standard", "standard", "standard"),
  page = c(74, 64, 70, 58, 60, 64, 61, 58, 64, 62, 61, 62, 58, 55, 51, 63, 58, 64, 58,
           65, 66, 79, 69, 70, 80, 55, 55, 64, 54, 86, 78, 37),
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
  local <- local_real_data()
  expect_equal(sa_stated_rtp("big-bass-bonanza-50000-standard-spins"), c(standard = 96.71))
  if (!local) return()
  s <- sa_studies()
  for (i in which(s$stated_rtp_source == "game")) {
    expect_equal(sa_stated_rtp(s$study[i])[[s$mode[i]]], s$stated_rtp_percent[i],
                 info = paste(s$study[i], s$mode[i]))
  }
})

test_that("a demo without an RTP gives none, and the summary names the studio", {
  local_real_data()
  expect_message(r <- sa_stated_rtp("the-dog-house-100000-standard-spins"), "studio")
  expect_length(r, 0)
  s <- sa_studies()
  i <- which(s$study == "the-dog-house-100000-standard-spins")
  expect_equal(s$stated_rtp_source[i], "studio")
  expect_equal(s$stated_rtp_percent[i], 96.51)
})

MEGAWAYS <- "the-dog-house-megaways-50000-spins-2000-bonus-buys"

test_that("one studio figure for the whole game stands in the standard row only", {
  local_real_data()
  expect_message(r <- sa_stated_rtp(MEGAWAYS), "studio")
  expect_length(r, 0)
  s <- sa_studies()
  rows <- s[s$study == MEGAWAYS, , drop = FALSE]
  expect_equal(rows$mode, c("standard", "bonus_buy_raining_wilds", "bonus_buy_sticky_wilds"))
  expect_equal(rows$stated_rtp_percent, c(96.55, NA, NA))
  expect_equal(rows$stated_rtp_source, c("studio", NA, NA))
})

test_that("two buys at one price load as two modes", {
  local_real_data()
  raining <- sa_rounds(MEGAWAYS, mode = "bonus_buy_raining_wilds")
  sticky <- sa_rounds(MEGAWAYS, mode = "bonus_buy_sticky_wilds")
  expect_equal(nrow(raining), 1000)
  expect_equal(nrow(sticky), 1000)
  expect_equal(unique(c(raining$debit_credits, sticky$debit_credits)), 20)
})

test_that("summary.csv lists every study and the page figures", {
  local <- local_real_data()
  s <- sa_studies()
  expect_true("big-bass-bonanza-50000-standard-spins" %in% s$study)
  if (local) {
    # Every way of spinning in the data has its page figure in the table above, so no study goes unchecked.
    spins <- s[!is.na(s$middle_100_spin_return_percent), ]
    expect_setequal(paste(spins$study, spins$mode), paste(PAGE_MIDDLE_100$study, PAGE_MIDDLE_100$mode))
  }
  i <- which(s$study == "big-bass-bonanza-50000-standard-spins" & s$mode == "standard")
  expect_equal(floor(s$middle_100_spin_return_percent[i] + 0.5), 74)
})

test_that("the list slotaudit.com serves carries the figures of summary.csv", {
  skip_if_not_installed("jsonlite")
  local_real_data()
  site <- tryCatch(suppressMessages(sa_studies("https://slotaudit.com/data/v1/studies.json")),
                   error = function(e) skip(conditionMessage(e)))
  both <- merge(as.data.frame(unclass(sa_studies())), as.data.frame(unclass(site)), by = c("study", "mode"))
  # The site may be a study ahead of the data repository, never behind it.
  expect_equal(nrow(both), nrow(sa_studies()))
  expect_equal(both$paid_rounds.x, both$paid_rounds.y)
  expect_equal(both$observed_return_percent.x, both$observed_return_percent.y, tolerance = 1e-4)
  game <- which(both$stated_rtp_source.x == "game")
  expect_equal(both$stated_rtp_percent.x[game], both$stated_rtp_percent.y[game])
  expect_equal(floor(both$middle_100_spin_return_percent.x + 0.5), both$middle_100_spin_return_percent.y)
})

test_that("a simulated 100-spin session median sits below its mean", {
  local_real_data()
  r <- sa_rounds("big-bass-bonanza-50000-standard-spins", mode = "standard")
  sims <- sa_simulate_sessions(r, spins = 100, n = 2000, seed = 7)
  v <- as.numeric(sims)
  expect_lt(abs(mean(v) - as.numeric(sa_return(r))), 5)
  expect_lt(slotauditr:::sa_quantile(v, 0.5), mean(v))
})
