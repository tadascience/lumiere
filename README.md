# lumiere

> Shed light on your cinematic universe.

Lumière is an R package, in early development, for understanding and
sharing your cinematic taste: your diary, your reviews, and what they say
about why you like what you like.

```r
library(lumiere)
library(dplyr)

# The latest 50 diary entries of a public profile, from its RSS feed.
cunk <- read_letterboxd("cunkoncinema") |>
  select(title, year, watched_date, rating, review) |>
  filter(rating == 1)

# Print the one-star reviews.
cat(
  sprintf(
    "%s (%d) %s\nwatched %s\n\n%s\n\n",
    cunk$title, cunk$year, strrep("\u2605", cunk$rating),
    format(cunk$watched_date, "%d %B %Y"),
    vapply(cunk$review, \(x) paste(strwrap(x, 72), collapse = "\n"), "")
  ),
  sep = "---\n"
)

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
