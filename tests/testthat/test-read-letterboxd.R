feed <- function() xml2::read_xml(test_path("fixtures", "feed.xml"))

test_that("parse_letterboxd_rss() gives the documented schema", {
  out <- parse_letterboxd_rss(feed())
  expect_named(out, c(
    "entry_id", "title", "year", "watched_date", "rewatch", "rating",
    "liked", "tmdb_id", "review", "url", "poster_url", "published_at"
  ))
  expect_equal(nrow(out), 2L) # the list item is dropped
})

test_that("parse_letterboxd_rss() types and values are right", {
  out <- parse_letterboxd_rss(feed())
  expect_equal(out$title, c("The Invented Lighthouse", "Fictional Harbour"))
  expect_equal(out$year, c(2001L, 1999L))
  expect_equal(out$watched_date, as.Date(c("2026-12-08", "2026-12-07")))
  expect_equal(out$rewatch, c(FALSE, TRUE))
  expect_equal(out$rating, c(3.5, NA))
  expect_equal(out$liked, c(TRUE, FALSE))
  expect_equal(out$tmdb_id, c(101L, 102L))
  expect_equal(out$poster_url, c("https://example.test/poster-1.jpg", "https://example.test/poster-2.jpg"))
  expect_equal(
    out$published_at[1],
    as.POSIXct("2026-12-08 13:01:34", tz = "UTC")
  )
})

test_that("reviews keep paragraphs, and watch-only entries have none", {
  out <- parse_letterboxd_rss(feed())
  expect_equal(out$review, c("A made-up review.\n\nWith a second paragraph.", NA))
})

test_that("parsing does not depend on the locale", {
  skip_if(Sys.getlocale("LC_TIME") == "C")
  old <- Sys.getlocale("LC_TIME")
  on.exit(Sys.setlocale("LC_TIME", old))
  suppressWarnings(Sys.setlocale("LC_TIME", "fr_FR.UTF-8"))
  expect_false(anyNA(parse_letterboxd_rss(feed())$published_at))
})

test_that("read_letterboxd() validates its input", {
  expect_error(read_letterboxd(1), "username")
  expect_error(read_letterboxd(c("a", "b")), "username")
  expect_error(read_letterboxd(""), "username")
})
