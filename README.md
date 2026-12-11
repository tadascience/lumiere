# lumiere

> Shed light on your cinematic universe.

<!-- badges: start -->
[![R-CMD-check](https://github.com/tadascience/lumiere/actions/workflows/check.yaml/badge.svg)](https://github.com/tadascience/lumiere/actions/workflows/check.yaml)
<!-- badges: end -->

Lumière is an R package, in early development, for understanding and
sharing your cinematic taste: your diary, your reviews, and what they say
about why you like what you like.

## Installation

Lumière is not on CRAN yet. Install the development version from GitHub with
[pak](https://pak.r-lib.org/):

```r
# install.packages("pak")
pak::pak("tadascience/lumiere")
```

The example below also uses dplyr and cli: `pak::pak(c("dplyr", "cli"))`.

## Example

```r
library(lumiere)
library(dplyr)
library(cli)

# The latest 50 diary entries of a public profile, from its RSS feed.
cunk <- read_letterboxd("cunkoncinema") |>
  select(title, year, watched_date, rating, review) |>
  filter(rating == 1)

# Print the one-star reviews.
for (i in seq_len(nrow(cunk))) {
  with(cunk[i, ], {
    cat_line(rule(left = style_bold(title), right = col_cyan(year)))
    cat_line(
      col_yellow(strrep("\u2605", rating)), "  ",
      col_grey("watched ", format(watched_date, "%d %B %Y"))
    )
    cat_line()
    cat_line(strwrap(review, 72))
    cat_line()
  })
}

# For your full history, read your own export instead (Settings, Data, Export):
# diary <- read_letterboxd_export("letterboxd-your_name.zip")
```

This is a plain code block, so it never runs on CI: it makes a live request to
Letterboxd, so run it by hand, on your own machine, and once. Reviews belong to
their authors: quote briefly and link to the source, do not republish them.

## Status

Pre-release. Acquisition exists: the RSS feed (the latest 50 diary entries
at most, observed, no paging) and the member's own export (full history).
Planned: TMDB enrichment and descriptive statistics. Lumière stays small on purpose: it gives you tidy tibbles,
and you combine them with your own AI tooling or other packages.

## Data and attribution

Lumière uses the two machine-readable routes Letterboxd points members to:
the profile RSS feed and the member's own export. It does not use
Letterboxd's API, which is by request only and not granted for data
analysis, LLM or personal projects. Lumière is not affiliated with,
endorsed by or approved by Letterboxd or TMDB. Reviews belong to their authors. The package ships no third-party
data: use it on your own account. TMDB features, when added, need your own
TMDB API key and are subject to TMDB's terms.

## Licence

MIT.
