# Lumière

R package `lumiere`: personal cinema analytics and discovery. Reads a
person's diary (Letterboxd), enriches films, analyses taste, and will
produce a shareable "Cinema Wrapped". Tagline: "Shed light on your
cinematic universe."

## Build and test

Run R with English messages:

```sh
LANGUAGE=en Rscript -e 'devtools::document(); devtools::test(); devtools::check()'
```

## Architecture

- Tidy data throughout (tibbles). One normalised schema per layer.
- Separate acquisition, enrichment, analysis and rendering. Computation
  never depends on presentation.
- Independent of any one source: Letterboxd specifics stay in the
  acquisition layer (`read_letterboxd()` and its parser).
- Keep lumiere tight (Romain, 2026-12-11): it gets cinema data into tidy
  tibbles, enriches it and describes it. It does not integrate LLMs,
  recommend films, render reports or ship an app. Users combine its
  tibbles with their own AI tooling or other packages.

## Data and legal invariants

- Never commit or ship third-party content as data: no Letterboxd
  reviews of other people, no TMDB data. Tests use fabricated fixtures.
  Local, real data goes under `data-raw/private/`, which is ignored.
- The Letterboxd API is not an option: access is by request only and
  Letterboxd states it is not granting it for data analysis,
  visualisation, recommendation, LLM or GPT-related, or private or
  personal projects (letterboxd.com/api-beta/, read 2026-12-11). The
  routes Letterboxd itself points to are the member's own export and the
  profile RSS feed, and TMDB for film metadata. Do not build on the API
  or scrape the site.
- Acquisition makes one polite request per call, identifies itself, and
  never crawls many accounts.
- TMDB: the user supplies their own API key, any cache lasts at most six
  months, and attribution is required where TMDB content is displayed.
- Users may pass review text, ratings and dates to an LLM of their own.
  TMDB content must never go to one.
- The README and docs state that Lumière is not affiliated with
  Letterboxd or TMDB.

## Conventions

- Roxygen with markdown, testthat 3e, native pipe.
- Function names are exploratory until agreed by the maintainer.
