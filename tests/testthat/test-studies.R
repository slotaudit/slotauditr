# These tests mirror the Python tests of the data repository
# (python/tests/test_slotaudit.py). They read the full files: from the folder in
# SLOTAUDIT_DATA when it is set (a checkout of slotaudit/slotaudit-data), else
# from GitHub (skipped offline and on CRAN).

# What the live study pages print for "the middle 100-spin stretch",
# read on slotaudit.com on 2026-12-19, for the two Dog House studies on 2026-12-20
# for The Dog House Megaways, Starlight Princess and Big Bass Splash 1000 on
# 2026-12-21, and for the nine studies of 2026-12-23 on that day (same table as
# the Python tests).
PAGE_MIDDLE_100 <- read.csv(stringsAsFactors = FALSE, text = "study,mode,page
big-bass-bonanza-50000-standard-spins,standard,74
big-bass-splash-1000-standard-v-ante-v-two-bonus-buys,standard,64
big-bass-splash-1000-standard-v-ante-v-two-bonus-buys,ante,70
big-bass-splash-50000-spins-1000-bonus-buys,standard,58
big-bass-trophy-catch-standard-v-ante-v-two-bonus-buys,standard,60
big-bass-trophy-catch-standard-v-ante-v-two-bonus-buys,ante,64
bigger-bass-bonanza-100000-standard-spins,standard,61
bigger-bass-splash-standard-v-ante-v-two-bonus-buys,standard,58
bigger-bass-splash-standard-v-ante-v-two-bonus-buys,ante,64
gates-of-olympus-1000-standard-v-ante,standard,62
gates-of-olympus-1000-standard-v-ante,ante,61
gates-of-olympus-standard-v-ante-v-bonus-buy,standard,62
gates-of-olympus-standard-v-ante-v-bonus-buy,ante,58
gates-of-olympus-super-scatter-standard-v-ante-v-two-bonus-buys,standard,55
gates-of-olympus-super-scatter-standard-v-ante-v-two-bonus-buys,ante,51
starlight-princess-1000-standard-v-ante-v-bonus-buy,standard,63
starlight-princess-1000-standard-v-ante-v-bonus-buy,ante,58
starlight-princess-standard-v-ante-v-bonus-buy,standard,64
starlight-princess-standard-v-ante-v-bonus-buy,ante,58
sugar-rush-1000-spins-v-two-bonus-buys,standard,65
sugar-rush-50000-spins-1000-bonus-buys,standard,66
sweet-bonanza-1000-standard-v-ante-v-two-bonus-buys,standard,79
sweet-bonanza-1000-standard-v-ante-v-two-bonus-buys,ante,69
sweet-rush-bonanza-standard-v-ante-v-two-bonus-buys,standard,70
sweet-rush-bonanza-standard-v-ante-v-two-bonus-buys,ante,80
the-dog-house-100000-standard-spins,standard,55
the-dog-house-dog-or-alive-50000-spins-1000-bonus-buys,standard,55
the-dog-house-megaways-50000-spins-2000-bonus-buys,standard,64
wild-west-gold-50000-spins-1000-bonus-buys,standard,54
wolf-gold-100000-standard-spins,standard,86
wolf-gold-4-pack-50000-spins-1000-bonus-buys,standard,78
zeus-vs-hades-50000-hades-spins-v-two-bonus-buys,standard,37
sweet-bonanza-standard-v-ante-v-bonus-buy,standard,78
sweet-bonanza-standard-v-ante-v-bonus-buy,ante,65
sugar-rush-super-scatter-standard-v-ante-v-two-bonus-buys,standard,60
sugar-rush-super-scatter-standard-v-ante-v-two-bonus-buys,ante,60
john-hunter-and-the-book-of-tut-50000-spins-1000-bonus-buys,standard,65
gravity-bonanza-50000-spins-1000-bonus-buys,standard,54
sweet-bonanza-xmas-50000-spins-1000-bonus-buys,standard,80
buffalo-king-megaways-50000-spins-1000-bonus-buys,standard,72
madame-destiny-megaways-50000-spins-1000-bonus-buys,standard,79
fruit-party-50000-spins-1000-bonus-buys,standard,60
big-bass-bonanza-1000-50000-spins-counted-twice,standard,68
big-bass-bonanza-1000-50000-spins-counted-twice/repeat,standard,55
curse-of-the-werewolf-megaways-50000-spins-1000-bonus-buys,standard,70
the-dog-house-multihold-50000-spins-1000-bonus-buys,standard,51
jokers-jewels-50000-spins,standard,84
buffalo-king-50000-spins-1000-bonus-buys,standard,64
christmas-big-bass-bonanza-50000-spins-1000-bonus-buys,standard,78
")

local_real_data <- function(env = parent.frame()) {
  local <- Sys.getenv("SLOTAUDIT_DATA", "")
  if (nzchar(local) && !sa_is_url_test(local)) {
    old <- options(slotauditr.data = local, slotauditr.cache = tempfile("sa-cache"))
  } else {
    testthat::skip_on_cran()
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
  skip_on_cran()
  local_real_data()
  site <- suppressMessages(sa_studies("https://slotaudit.com/data/v1/studies.json"))
  skip_if(is.null(site), "slotaudit.com did not answer")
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

test_that("the two data sets are the files of release 1.7.0", {
  local <- local_real_data()
  expect_equal(big_bass_bonanza, sa_rounds("big-bass-bonanza-50000-standard-spins"))
  # The repository may be studies ahead of the release; a published study does not change.
  now <- sa_studies()
  now$game <- gsub("\u2013", "-", now$game)
  now <- now[match(paste(slot_studies$study, slot_studies$mode), paste(now$study, now$mode)), ]
  expect_equal(as.list(slot_studies), as.list(now))
})
