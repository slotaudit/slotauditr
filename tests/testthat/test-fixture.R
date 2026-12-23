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
