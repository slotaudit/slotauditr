# Tests that read the small fixture never touch the network or the user cache.
fixture_dir <- function() testthat::test_path("fixtures")
