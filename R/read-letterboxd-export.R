#' Read a Letterboxd data export
#'
#' A member can download their own data from the Letterboxd website
#' (Settings, Data, Export). The export is a ZIP of CSV files with the full
#' history, unlike the RSS feed read by [read_letterboxd()], which holds the
#' latest 50 entries. Use it for your own account: the export is your own
#' content.
#'
#' The export has no TMDB id, so `tmdb_id` is `NA`. Films are identified by
#' their `Letterboxd URI`. Only the files needed are read: `profile.csv`, with
#' personal details, is never opened.
#'
#' Lumière is not affiliated with, endorsed by or approved by Letterboxd.
#'
#' @param path The ZIP file as downloaded, or the directory it was extracted
#'   to.
#' @param what What to read: `"diary"` (default), `"watched"`, `"watchlist"`
#'   or `"liked"`.
#'
#' @return For `"diary"`, a tibble with the same columns as
#'   [read_letterboxd()]. `review` comes from `reviews.csv`, matched on the
#'   `Letterboxd URI`. `liked` is `TRUE` when the film is in the liked films,
#'   matched on title and year. `poster_url` is `NA`, and `published_at` is
#'   the logging date at midnight UTC.
#'
#'   For the other values, a tibble of films with columns `title`, `year`,
#'   `date` (when it was watched, added or liked) and `url`.
#' @export
read_letterboxd_export <- function(path, what = c("diary", "watched", "watchlist", "liked")) {
  what <- rlang::arg_match(what)
  if (!rlang::is_string(path) || !nzchar(path)) {
    rlang::abort("`path` must be the path to a Letterboxd export (a ZIP or a directory).")
  }
  path <- path.expand(path)
  if (dir.exists(path)) {
    root <- path
  } else if (file.exists(path)) {
    root <- tempfile("lumiere-export-")
    on.exit(unlink(root, recursive = TRUE), add = TRUE)
    dir.create(root)
    wanted <- c("diary.csv", "reviews.csv", "watched.csv", "watchlist.csv", "likes/films.csv")
    listed <- utils::unzip(path, list = TRUE)$Name
    utils::unzip(path, files = intersect(wanted, listed), exdir = root)
  } else {
    rlang::abort(paste0("No such file or directory: ", path))
  }

  switch(what,
    diary = export_diary(root),
    watched = export_films(root, "watched.csv"),
    watchlist = export_films(root, "watchlist.csv"),
    liked = export_films(root, file.path("likes", "films.csv"))
  )
}

read_export_csv <- function(root, file) {
  path <- file.path(root, file)
  if (!file.exists(path)) {
    rlang::abort(paste0("`", file, "` is not in the export. Is this a Letterboxd export?"))
  }
  utils::read.csv(
    path, colClasses = "character", na.strings = "", check.names = FALSE,
    fileEncoding = "UTF-8", encoding = "UTF-8", stringsAsFactors = FALSE
  )
}

export_films <- function(root, file) {
  x <- read_export_csv(root, file)
  tibble::tibble(
    title = x$Name,
    year = as.integer(x$Year),
    date = as.Date(x$Date),
    url = x[["Letterboxd URI"]]
  )
}

export_diary <- function(root) {
  diary <- read_export_csv(root, "diary.csv")
  reviews <- if (file.exists(file.path(root, "reviews.csv"))) read_export_csv(root, "reviews.csv") else NULL
  likes <- if (file.exists(file.path(root, "likes", "films.csv"))) read_export_csv(root, file.path("likes", "films.csv")) else NULL

  uri <- diary[["Letterboxd URI"]]
  review <- if (is.null(reviews)) rep(NA_character_, nrow(diary)) else reviews$Review[match(uri, reviews[["Letterboxd URI"]])]
  liked <- if (is.null(likes)) rep(FALSE, nrow(diary)) else {
    paste(diary$Name, diary$Year) %in% paste(likes$Name, likes$Year)
  }

  tibble::tibble(
    entry_id = uri,
    title = diary$Name,
    year = as.integer(diary$Year),
    watched_date = as.Date(diary[["Watched Date"]]),
    rewatch = diary$Rewatch %in% "Yes",
    rating = as.numeric(diary$Rating),
    liked = liked,
    tmdb_id = rep(NA_integer_, nrow(diary)),
    review = review,
    url = uri,
    poster_url = rep(NA_character_, nrow(diary)),
    published_at = as.POSIXct(diary$Date, tz = "UTC")
  )
}
