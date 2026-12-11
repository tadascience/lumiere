# lumiere

> Shed light on your cinematic universe.

Lumière is an R package, in early development, for understanding and
sharing your cinematic taste: your diary, your reviews, and what they say
about why you like what you like.

```r
library(lumiere)

diary <- read_letterboxd("some_member")
```

## Status

Pre-release. Only acquisition from a Letterboxd RSS feed exists so far.
The feed holds the latest 50 diary entries at most (observed), with no
paging: the full history needs the member's own export.
Planned: import of Letterboxd exports, TMDB enrichment and descriptive
statistics. Lumière stays small on purpose: it gives you tidy tibbles,
and you combine them with your own AI tooling or other packages.

## Data and attribution

Lumière is not affiliated with, endorsed by or approved by Letterboxd or
TMDB. Reviews belong to their authors. The package ships no third-party
data: use it on your own account. TMDB features, when added, need your own
TMDB API key and are subject to TMDB's terms.

## Licence

MIT.
