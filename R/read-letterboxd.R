#' Read a Letterboxd diary into a tidy tibble
#'
#' Fetches the public RSS feed that Letterboxd publishes for a member
#' (`https://letterboxd.com/<user>/rss/`) and normalises it. The feed holds
#' the latest 50 diary entries at most (observed, not documented by
#' Letterboxd) and has no paging, so for a frequent logger it covers only a
#' few weeks. For the full history, use the member's own export.
#'
#' This makes a single request per call. Use it on your own account, or for
#' light demonstrations: do not use it to collect other people's reviews in
#' bulk. Reviews remain the copyright of their authors, so do not
#' redistribute them.
#'
#' Lumière is not affiliated with, endorsed by or approved by Letterboxd.
#'
#' @param user A Letterboxd username.
#'
#' @return A tibble with one row per diary entry and columns:
#'   `entry_id`, `title`, `year`, `watched_date`, `rewatch`, `rating`
#'   (0.5 to 5, `NA` if unrated), `liked`, `tmdb_id`, `review` (`NA` if
#'   none), `url`, `poster_url`, `published_at` (UTC).
#' @export
read_letterboxd <- function(user) {
  if (!rlang::is_string(user) || !nzchar(user)) {
    rlang::abort("`user` must be a single Letterboxd username.")
  }
  url <- paste0("https://letterboxd.com/", utils::URLencode(user, reserved = TRUE), "/rss/")
  resp <- httr2::request(url) |>
    httr2::req_user_agent("lumiere R package") |>
    httr2::req_error(body = function(resp) "Is the username right, and the profile public?") |>
    httr2::req_perform()
  parse_letterboxd_rss(httr2::resp_body_xml(resp))
}

# Turns an xml2 document of a Letterboxd RSS feed into the tidy schema.
# Items without a film (for example lists) are dropped.
parse_letterboxd_rss <- function(doc) {
  items <- xml2::xml_find_all(doc, "//item[*[local-name() = 'filmTitle']]")

  field <- function(name) {
    vapply(items, function(item) {
      xml2::xml_text(xml2::xml_find_first(item, paste0("./*[local-name() = '", name, "']")))
    }, character(1))
  }
  yes <- function(x) x == "Yes"

  parsed <- lapply(field("description"), parse_description)

  tibble::tibble(
    entry_id = field("guid"),
    title = field("filmTitle"),
    year = as.integer(field("filmYear")),
    watched_date = as.Date(field("watchedDate")),
    rewatch = yes(field("rewatch")),
    rating = as.numeric(field("memberRating")),
    liked = yes(field("memberLike")),
    tmdb_id = as.integer(field("movieId")),
    review = vapply(parsed, `[[`, character(1), "review"),
    url = field("link"),
    poster_url = vapply(parsed, `[[`, character(1), "poster_url"),
    published_at = parse_pub_date(field("pubDate"))
  )
}

# RFC 822 dates need an English month and day, whatever the user's locale.
parse_pub_date <- function(x) {
  withr_locale <- Sys.getlocale("LC_TIME")
  on.exit(Sys.setlocale("LC_TIME", withr_locale), add = TRUE)
  Sys.setlocale("LC_TIME", "C")
  as.POSIXct(x, format = "%a, %d %b %Y %H:%M:%S %z", tz = "UTC")
}

# The description is HTML: a poster paragraph, then review paragraphs (or a
# "Watched on ..." line when there is no review).
parse_description <- function(html) {
  empty <- list(review = NA_character_, poster_url = NA_character_)
  if (is.na(html) || !nzchar(html)) return(empty)
  frag <- xml2::read_html(paste0("<body>", html, "</body>"))
  img <- xml2::xml_attr(xml2::xml_find_first(frag, "//img"), "src")
  paras <- trimws(xml2::xml_text(xml2::xml_find_all(frag, "//p[not(.//img)]")))
  paras <- paras[nzchar(paras)]
  if (length(paras) == 1 && grepl("^Watched on ", paras)) paras <- character()
  list(
    review = if (length(paras)) paste(paras, collapse = "\n\n") else NA_character_,
    poster_url = img
  )
}
