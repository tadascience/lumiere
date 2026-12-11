export_dir <- function() test_path("fixtures", "export")

test_that("the diary has the same columns as the feed", {
  feed <- parse_letterboxd_rss(xml2::read_xml(test_path("fixtures", "feed.xml")))
  out <- read_letterboxd_export(export_dir())
  expect_named(out, names(feed))
  expect_equal(nrow(out), 2L)
})

test_that("the diary values are right", {
  out <- read_letterboxd_export(export_dir())
  expect_equal(out$title, c("The Invented Lighthouse", "Fictional Harbour"))
  expect_equal(out$year, c(2001L, 1999L))
  expect_equal(out$watched_date, as.Date(c("2026-03-01", "2026-03-04")))
  expect_equal(out$rewatch, c(FALSE, TRUE))
  expect_equal(out$rating, c(3.5, NA))
  expect_equal(out$liked, c(TRUE, FALSE))
  expect_equal(out$tmdb_id, c(NA_integer_, NA_integer_))
  expect_equal(out$published_at[1], as.POSIXct("2026-03-02", tz = "UTC"))
})

test_that("reviews are matched on the Letterboxd URI and keep their text", {
  out <- read_letterboxd_export(export_dir())
  expect_equal(
    out$review,
    c("A made-up review.\n\nWith a \"quoted\" second paragraph, and a comma.", NA)
  )
})

test_that("the film lists are read", {
  w <- read_letterboxd_export(export_dir(), "watchlist")
  expect_named(w, c("title", "year", "date", "url"))
  expect_equal(w$title, "A Film To Watch")
  expect_equal(nrow(read_letterboxd_export(export_dir(), "watched")), 2L)
  expect_equal(read_letterboxd_export(export_dir(), "liked")$year, 2001L)
})

test_that("a ZIP works, and profile.csv is not extracted", {
  skip_if(Sys.which("zip") == "")
  zip <- withr::local_tempfile(fileext = ".zip")
  withr::with_dir(export_dir(), utils::zip(zip, list.files(".", recursive = TRUE), flags = "-q"))
  expect_equal(read_letterboxd_export(zip), read_letterboxd_export(export_dir()))
  extracted <- NULL
  local_mocked_bindings(read_export_csv = function(root, file) {
    extracted <<- sort(list.files(root, recursive = TRUE))
    stop("stop")
  })
  try(read_letterboxd_export(zip), silent = TRUE)
  expect_false("profile.csv" %in% extracted)
})

test_that("a ZIP extracts only what the request needs", {
  skip_if(Sys.which("zip") == "")
  zip <- withr::local_tempfile(fileext = ".zip")
  withr::with_dir(export_dir(), utils::zip(zip, list.files(".", recursive = TRUE), flags = "-q"))
  extracted <- NULL
  local_mocked_bindings(export_films = function(root, file) {
    extracted <<- sort(list.files(root, recursive = TRUE))
    tibble::tibble()
  })
  read_letterboxd_export(zip, "watchlist")
  expect_equal(extracted, "watchlist.csv")
})

test_that("a ZIP without the required table extracts nothing and says so", {
  skip_if(Sys.which("zip") == "")
  dir <- withr::local_tempdir()
  writeLines("Date Joined,Email Address\n2026-01-01,not-read@example.test", file.path(dir, "profile.csv"))
  zip <- withr::local_tempfile(fileext = ".zip")
  withr::with_dir(dir, utils::zip(zip, "profile.csv", flags = "-q"))
  expect_error(read_letterboxd_export(zip), "diary.csv.*not in the ZIP")
})

test_that("a CSV with missing columns names them", {
  dir <- withr::local_tempdir()
  writeLines("Date,Name,Year\n2026-01-01,A,2000", file.path(dir, "watchlist.csv"))
  expect_error(read_letterboxd_export(dir, "watchlist"), "watchlist.csv.*Letterboxd URI")
})

test_that("bad input gives clear errors", {
  expect_error(read_letterboxd_export(1), "path")
  expect_error(read_letterboxd_export(tempfile()), "No such file")
  empty <- withr::local_tempdir()
  expect_error(read_letterboxd_export(empty), "Letterboxd export")
  expect_error(read_letterboxd_export(export_dir(), "bogus"), "what")
})
