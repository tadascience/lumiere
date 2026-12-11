# lumiere

> Shed light on your cinematic universe.

<!-- badges: start -->
[![R-CMD-check](https://github.com/tadascience/lumiere/actions/workflows/check.yaml/badge.svg)](https://github.com/tadascience/lumiere/actions/workflows/check.yaml)
<!-- badges: end -->

Lumière is an R package, in early development, for understanding and
sharing your cinematic taste: your diary, your reviews, and what they say
about why you like what you like.

```r
library(lumiere)

# the latest 50 entries, from the public RSS feed
diary <- read_letterboxd("some_member")

# the full history, from your own export (Settings, Data, Export)
diary <- read_letterboxd_export("letterboxd-some_member.zip")
```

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
