local_fixture <- function(env = parent.frame()) {
  old <- options(slotauditr.data = normalizePath(fixture_dir()),
                 slotauditr.cache = tempfile("sa-cache"))
  withr::defer(options(old), envir = env)
  invisible(old)
}

test_that("sa_studies reads summary.csv and names the study page", {
  local_fixture()
  s <- sa_studies()
  expect_s3_class(s, "sa_studies")
  expect_equal(nrow(s), 2)
  expect_equal(s$study[1], "demo-study")
  expect_output(print(s), "https://slotaudit.com/studies", fixed = TRUE)
})

test_that("sa_studies reads the list slotaudit.com serves as the same columns", {
  skip_if_not_installed("jsonlite")
  site <- sa_studies(testthat::test_path("fixtures", "studies.json"))
  csv <- sa_studies(testthat::test_path("fixtures", "summary.csv"))
  expect_s3_class(site, "sa_studies")
  expect_equal(names(site), names(csv))
  same <- c("study", "game", "studio", "published", "mode", "paid_rounds", "observed_return_percent",
            "observed_return_ci95_low", "observed_return_ci95_high", "study_page")
  expect_equal(as.list(site)[same], as.list(csv)[same])
  # In this list a mode whose RTP the demo does not state is null, and so is a stretch the page does not print.
  expect_equal(site$stated_rtp_percent, c(96.5, NA))
  expect_equal(site$stated_rtp_source, c("game", NA))
  expect_equal(site$middle_100_spin_return_percent, c(63, NA))
  expect_output(print(site), "1 studies, 2 study-mode rows", fixed = TRUE)
})

test_that("a second count of a slot has rows of its own and the page of its study", {
  mode <- function(back) list(standard = list(counted_rounds = 50000, observed_return_percent = back))
  study <- list(id = "twice", slot = "Twice", studio = "Studio", published = "2026-12-30", page = "https://slotaudit.com/studies/twice",
                modes = mode(122), repeats = list(list(modes = mode(92))))
  rows <- slotauditr:::sa_site_studies(list(study))
  expect_equal(rows$study, c("twice", "twice/repeat"))
  expect_equal(rows$observed_return_percent, c(122, 92))
  expect_equal(rows$study_page, rep("https://slotaudit.com/studies/twice", 2))
  expect_equal(slotauditr:::sa_page("twice/repeat"), "https://slotaudit.com/studies/twice")
  expect_error(sa_rounds("twice/again"), "study folder name")
})

test_that("sa_studies refuses a json list when jsonlite is missing", {
  skip_if(requireNamespace("jsonlite", quietly = TRUE))
  tmp <- tempfile(fileext = ".json")
  writeLines("[]", tmp)
  expect_error(sa_studies(tmp), "jsonlite")
})

test_that("sa_rounds reads rounds and filters by mode", {
  local_fixture()
  r <- sa_rounds("demo-study")
  expect_s3_class(r, "sa_rounds")
  expect_equal(nrow(r), 14)
  expect_equal(attr(r, "study"), "demo-study")
  std <- sa_rounds("demo-study", mode = "standard")
  expect_equal(nrow(std), 10)
  expect_output(print(std), "https://slotaudit.com/studies/demo-study", fixed = TRUE)
  expect_error(sa_rounds("demo-study", mode = "bonus_buy"), "modes: standard, ante")
  expect_error(sa_rounds("../etc"), "study folder name")
})

test_that("a missing file says where the source is", {
  local_fixture()
  expect_error(sa_rounds("no-such-study"), "https://slotaudit.com/studies/no-such-study", fixed = TRUE)
})

test_that("a source on the web that is missing or has changed gives a message and NULL", {
  cache <- tempfile("sa-cache")
  old <- options(slotauditr.data = "https://localhost:9/none", slotauditr.cache = cache)
  withr::defer(options(old))
  put <- function(file, lines) {
    dir.create(file.path(cache, dirname(file)), recursive = TRUE, showWarnings = FALSE)
    writeLines(lines, file.path(cache, file))
  }
  # Files that arrived as an error page, or with other columns than before.
  put("studies/demo-study/rounds.csv", "<html>Not found</html>")
  put("studies/other-study/rounds.csv", c("a,b,c,d,e,f", "standard,1,1,1,0,0"))
  put("studies/demo-study/manifest.json", "{}")
  put("summary.csv", c("name", "x"))
  expect_message(r <- sa_rounds("demo-study"), "https://slotaudit.com/studies/demo-study", fixed = TRUE)
  expect_null(r)
  expect_message(r <- sa_rounds("other-study"), "expected columns")
  expect_null(r)
  expect_message(p <- sa_stated_rtp("demo-study"), "percentByMode")
  expect_null(p)
  expect_message(s <- sa_studies(), "no `study` column", fixed = TRUE)
  expect_null(s)
  # What could not be read is not kept.
  expect_length(list.files(cache, recursive = TRUE), 0)
})

test_that("a download that fails gives a message and NULL", {
  skip_on_cran()
  old <- options(slotauditr.data = "https://localhost:9/none", slotauditr.cache = tempfile("sa-cache"))
  withr::defer(options(old))
  expect_message(r <- sa_rounds("demo-study"), "Could not download https://localhost:9/none/studies/demo-study/rounds.csv", fixed = TRUE)
  expect_null(r)
  expect_message(s <- sa_studies(), "Could not download")
  expect_null(s)
})

test_that("downloads stay in the session's folder unless the user names one", {
  old <- options(slotauditr.cache = NULL)
  withr::defer(options(old))
  expect_equal(slotauditr:::sa_cache_dir(), file.path(tempdir(), "slotauditr"))
})

test_that("the data sets hold what their help says", {
  expect_s3_class(big_bass_bonanza, "sa_rounds")
  expect_equal(nrow(big_bass_bonanza), 50000)
  expect_equal(unique(big_bass_bonanza$mode), "standard")
  expect_equal(sort(unique(big_bass_bonanza$session)), 1:53)
  expect_equal(unique(big_bass_bonanza$debit_credits), 0.1)
  expect_output(print(sa_return(big_bass_bonanza)), "91.05%", fixed = TRUE)
  expect_output(print(sa_middle_stretch(big_bass_bonanza)), "the study page prints 74%", fixed = TRUE)
  expect_s3_class(slot_studies, "sa_studies")
  expect_equal(nrow(slot_studies), 62)
  expect_length(unique(slot_studies$study), 23)
  expect_equal(sum(slot_studies$paid_rounds), 1878000)
  expect_equal(sum(!is.na(slot_studies$stated_rtp_percent)), 57)
})

test_that("only the 100-spin stretch is said to stand on the study page", {
  local_fixture()
  std <- sa_rounds("demo-study", mode = "standard")
  expect_no_match(capture.output(print(sa_middle_stretch(std, size = 4))), "study page prints")
})

test_that("sa_stated_rtp reads percentByMode from the manifest", {
  local_fixture()
  expect_equal(sa_stated_rtp("demo-study"),
               c(standard = 96.5, ante = 96.5, bonus_buy = 96.49))
})

test_that("sa_return is paid over cost in percent", {
  local_fixture()
  std <- sa_rounds("demo-study", mode = "standard")
  ante <- sa_rounds("demo-study", mode = "ante")
  expect_equal(as.numeric(sa_return(std)), 70)
  expect_equal(as.numeric(sa_return(ante)), 50)
  expect_output(print(sa_return(std)), "Source: https://slotaudit.com/studies/demo-study", fixed = TRUE)
})

test_that("stretches are consecutive runs, sorted, with the page's interpolation", {
  local_fixture()
  std <- sa_rounds("demo-study", mode = "standard")
  expect_equal(as.numeric(sa_stretches(std, size = 4)), c(0, 125))
  expect_equal(as.numeric(sa_middle_stretch(std, size = 4)), 62.5)
  expect_equal(as.numeric(sa_stretches(std, size = 2)), c(0, 0, 0, 100, 250))
  expect_equal(as.numeric(sa_middle_stretch(std, size = 2)), 0)
  expect_equal(as.numeric(sa_middle_stretch(std, size = 5)), 70)
  expect_output(print(sa_middle_stretch(std, size = 4)), "https://slotaudit.com/studies/demo-study", fixed = TRUE)
  expect_output(print(sa_stretches(std, size = 4)), "https://slotaudit.com/studies/demo-study", fixed = TRUE)
})

test_that("stretches refuse mixed modes and impossible sizes", {
  local_fixture()
  all <- sa_rounds("demo-study")
  expect_error(sa_stretches(all, size = 2), "one mode")
  std <- sa_rounds("demo-study", mode = "standard")
  expect_error(sa_stretches(std, size = 11), "fewer than 11")
  expect_error(sa_stretches(std, size = 0), "at least 1")
  expect_error(sa_return(data.frame(x = 1)), "sa_rounds")
})

test_that("simulation is repeatable, restores the random state and stays in range", {
  local_fixture()
  std <- sa_rounds("demo-study", mode = "standard")
  set.seed(99)
  before <- runif(1)
  set.seed(99)
  a <- sa_simulate_sessions(std, spins = 20, n = 500, seed = 7)
  expect_equal(runif(1), before)
  b <- sa_simulate_sessions(std, spins = 20, n = 500, seed = 7)
  expect_equal(as.numeric(a), as.numeric(b))
  expect_length(a, 500)
  expect_false(is.unsorted(as.numeric(a)))
  expect_true(all(as.numeric(a) >= 0 & as.numeric(a) <= 500))
  expect_output(print(a), "https://slotaudit.com/studies/demo-study", fixed = TRUE)
})

test_that("the page rounds half up", {
  expect_equal(slotauditr:::sa_page_round(c(61.5, 61.49, 74.5)), c(62, 61, 75))
})

test_that("quantile interpolates like the pages", {
  q <- slotauditr:::sa_quantile
  expect_equal(q(c(0, 10), 0.5), 5)
  expect_equal(q(c(1, 2, 3), 0.5), 2)
  v <- c(0.5, 3, 7, 7.5, 20)
  expect_equal(q(v, c(0.05)), unname(quantile(v, 0.05)))
})
